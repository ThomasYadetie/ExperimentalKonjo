import Foundation
import Combine

class StockService: ObservableObject {
    @Published var topGainers: [StockGainer] = []
    @Published var topLosers: [StockGainer] = []
    @Published var trendingStocks: [StockGainer] = []
    @Published var marketOverview: MarketOverview?
    @Published var searchResults: [StockGainer] = []
    @Published var isLoading = false
    
    private var cancellables = Set<AnyCancellable>()
    private let decoder = JSONDecoder()
    
    init() {
        refreshAll()
    }
    
    func refreshAll() {
        fetchTradingViewStocks(isGainer: true)
        fetchTradingViewStocks(isGainer: false)
        fetchMarketOverview()
        // Trending stocks can be derived from the gainers or stay as special picks
    }
    
    // MARK: - Yahoo Finance Integration (for Details)
    func fetchStockDetail(symbol: String, completion: @escaping (StockGainer?) -> Void) {
        let urlString = "https://query1.finance.yahoo.com/v8/finance/chart/\(symbol.uppercased())"
        guard let url = URL(string: urlString) else { return }
        
        var request = URLRequest(url: url)
        request.setValue("Mozilla/5.0", forHTTPHeaderField: "User-Agent")
        
        URLSession.shared.dataTaskPublisher(for: request)
            .map(\.data)
            .sink(receiveCompletion: { _ in }, receiveValue: { data in
                if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let chart = json["chart"] as? [String: Any],
                   let result = (chart["result"] as? [[String: Any]])?.first,
                   let meta = result["meta"] as? [String: Any] {
                    
                    let price = meta["regularMarketPrice"] as? Double ?? 0.0
                    let prevClose = meta["previousClose"] as? Double ?? price
                    let volume = meta["regularMarketVolume"] as? Int ?? 0
                    let percentChange = ((price - prevClose) / prevClose) * 100
                    
                    DispatchQueue.main.async {
                        let stock = StockGainer(
                            symbol: symbol,
                            company: symbol, // Metadata might not have full name
                            price: price,
                            percentChange: percentChange,
                            volume: volume,
                            source: "Yahoo Finance"
                        )
                        completion(stock)
                    }
                }
            })
            .store(in: &self.cancellables)
    }
    
    // MARK: - TradingView Integration (for Lists)
    func fetchTradingViewStocks(isGainer: Bool) {
        self.isLoading = true
        let url = URL(string: "https://scanner.tradingview.com/america/scan")!
        
        let filter: [[String: Any]] = [
            ["left": "change", "operation": isGainer ? "greater" : "less", "right": 0],
            ["left": "type", "operation": "equal", "right": "stock"],
            ["left": "exchange", "operation": "in_range", "right": ["NASDAQ", "NYSE", "AMEX"]]
        ]
        
        let body: [String: Any] = [
            "filter": filter,
            "options": ["lang": "en"],
            "symbols": ["query": ["types": []], "tickers": []],
            "columns": ["logoid", "name", "close", "change", "change_abs", "Recommend.All", "volume"],
            "sort": ["sortBy": "change", "sortOrder": isGainer ? "desc" : "asc"],
            "range": [0, 20]
        ]
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Mozilla/5.0", forHTTPHeaderField: "User-Agent")
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        URLSession.shared.dataTaskPublisher(for: request)
            .map(\.data)
            .sink(receiveCompletion: { _ in 
                DispatchQueue.main.async { self.isLoading = false }
            }, receiveValue: { data in
                if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let dataArray = json["data"] as? [[String: Any]] {
                    
                    let stocks: [StockGainer] = dataArray.compactMap { item in
                        guard let d = item["d"] as? [Any], d.count >= 7 else { return nil }
                        
                        var symbol = item["s"] as? String ?? ""
                        if symbol.contains(":") {
                            symbol = symbol.components(separatedBy: ":").last ?? symbol
                        }
                        
                        return StockGainer(
                            symbol: symbol,
                            company: d[1] as? String ?? symbol,
                            price: d[2] as? Double ?? 0.0,
                            percentChange: d[3] as? Double ?? 0.0,
                            volume: d[6] as? Int ?? 0,
                            source: "TradingView"
                        )
                    }
                    
                    DispatchQueue.main.async {
                        if isGainer {
                            self.topGainers = stocks
                            self.trendingStocks = Array(stocks.prefix(3))
                        } else {
                            self.topLosers = stocks
                        }
                    }
                }
            })
            .store(in: &self.cancellables)
    }
    
    func fetchMarketOverview() {
        // Keeping simulation for Indices as they often require different APIs or premium TradingView endpoints
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            let indices = [
                "SPX": MarketIndex(symbol: "SPX", name: "S&P 500", price: 5800.25, change: 0.45, changePercent: 0.0008),
                "IXIC": MarketIndex(symbol: "IXIC", name: "Nasdaq", price: 18500.75, change: 85.30, changePercent: 0.0046),
                "DJI": MarketIndex(symbol: "DJI", name: "Dow Jones", price: 43200.50, change: -120.25, changePercent: -0.0028)
            ]
            
            let sentiment = MarketSentiment(overall: "Cautiously Optimistic", risk: "Moderate Risk-On", volatility: "Low to Moderate")
            
            self.marketOverview = MarketOverview(indices: indices, sentiment: sentiment, status: "OPEN", timestamp: Date().description)
        }
    }
    
    func searchStocks(query: String) {
        guard !query.isEmpty else {
            self.searchResults = []
            return
        }
        
        // In real app, search would hit an endpoint like TradingView suggests or Yahoo's search
        // For now, we search against the fetched gainers/losers to show it works
        let combined = topGainers + topLosers
        self.searchResults = combined.filter { 
            $0.symbol.lowercased().contains(query.lowercased()) || 
            $0.company.lowercased().contains(query.lowercased())
        }
    }
}
