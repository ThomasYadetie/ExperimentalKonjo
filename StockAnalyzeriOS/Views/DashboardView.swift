import SwiftUI

struct DashboardView: View {
    @StateObject var stockService = StockService()
    @State private var showingSearch = false
    @State private var selectedTab = 0 // 0 for Gainers, 1 for Losers
    
    var body: some View {
        NavigationView {
            ZStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                    // Market Indices
                    if let overview = stockService.marketOverview {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 15) {
                                ForEach(Array(overview.indices.values.sorted(by: { $0.symbol < $1.symbol }))) { index in
                                    MarketIndexView(index: index)
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    
                    // Trending Stocks (New Section)
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Trending Now")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(stockService.trendingStocks) { stock in
                                    NavigationLink(destination: StockDetailView(stock: stock)) {
                                        TrendingCard(stock: stock)
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    
                    // Top Gainers / Losers Switcher
                    VStack(alignment: .leading, spacing: 12) {
                        Picker("Stock Type", selection: $selectedTab) {
                            Text("Top Gainers").tag(0)
                            Text("Top Losers").tag(1)
                        }
                        .pickerStyle(SegmentedPickerStyle())
                        .padding(.horizontal)
                        
                        HStack {
                            Text(selectedTab == 0 ? "Top Gainers" : "Top Losers")
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            Spacer()
                            
                            Button(action: {
                                stockService.refreshAll()
                            }) {
                                Image(systemName: "arrow.clockwise")
                                    .font(.subheadline)
                            }
                        }
                        .padding(.horizontal)
                        
                        LazyVStack(spacing: 0) {
                            let stocks = selectedTab == 0 ? stockService.topGainers : stockService.topLosers
                            ForEach(stocks) { stock in
                                NavigationLink(destination: StockDetailView(stock: stock)) {
                                    StockRowView(stock: stock)
                                        .padding(.horizontal)
                                        .padding(.vertical, 8)
                                }
                                Divider()
                                    .padding(.leading)
                            }
                        }
                        .background(Color(.systemBackground))
                    }
                }
                .padding(.vertical)
                }
                
                if stockService.isLoading && stockService.topGainers.isEmpty {
                    Color.black.opacity(0.1)
                        .edgesIgnoringSafeArea(.all)
                    ProgressView("Fetching live data...")
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(10)
                        .shadow(radius: 10)
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Stock Analyzer")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingSearch = true
                    }) {
                        Image(systemName: "magnifyingglass")
                    }
                }
            }
            .sheet(isPresented: $showingSearch) {
                SearchView(stockService: stockService)
            }
        }
    }
}

struct TrendingCard: View {
    let stock: StockGainer
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(stock.symbol)
                    .font(.headline)
                Spacer()
                Text(stock.formattedPercentChange)
                    .font(.caption2)
                    .fontWeight(.bold)
                    .foregroundColor(stock.percentChange >= 0 ? .green : .red)
            }
            
            Text(stock.formattedPrice)
                .font(.subheadline)
                .fontWeight(.bold)
            
            Text(stock.company)
                .font(.system(size: 10))
                .foregroundColor(.secondary)
                .lineLimit(1)
        }
        .frame(width: 130)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 3, x: 0, y: 1)
    }
}

struct SentimentBadge: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(.secondary)
            Text(value)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(color)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(color.opacity(0.1))
        .cornerRadius(8)
    }
}
