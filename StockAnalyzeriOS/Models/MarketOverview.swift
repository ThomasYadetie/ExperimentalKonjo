import Foundation

struct MarketIndex: Identifiable, Codable {
    var id: String { symbol }
    let symbol: String
    let name: String
    var price: Double
    var change: Double
    var changePercent: Double
    
    var formattedPrice: String {
        String(format: "%.2f", price)
    }
    
    var formattedChange: String {
        let prefix = change >= 0 ? "+" : ""
        return String(format: "%@%.2f (%.2f%%)", prefix, change, changePercent * 100)
    }
}

struct MarketSentiment: Codable {
    var overall: String
    var risk: String
    var volatility: String
}

struct MarketOverview: Codable {
    var indices: [String: MarketIndex]
    var sentiment: MarketSentiment
    var status: String
    var timestamp: String
}
