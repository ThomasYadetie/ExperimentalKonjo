import Foundation

struct StockGainer: Identifiable, Codable {
    var id: String { symbol }
    let symbol: String
    let company: String
    var price: Double
    var percentChange: Double
    var volume: Int
    var source: String
    
    var formattedPrice: String {
        String(format: "$%.2f", price)
    }
    
    var formattedPercentChange: String {
        let prefix = percentChange >= 0 ? "+" : ""
        return String(format: "%@%.2f%%", prefix, percentChange)
    }
    
    var formattedVolume: String {
        if volume >= 1_000_000 {
            return String(format: "%.1fM", Double(volume) / 1_000_000)
        } else if volume >= 1_000 {
            return String(format: "%.1fK", Double(volume) / 1_000)
        }
        return "\(volume)"
    }
}
