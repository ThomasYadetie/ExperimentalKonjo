import SwiftUI

struct StockDetailView: View {
    let stock: StockGainer
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                VStack(alignment: .leading, spacing: 4) {
                    Text(stock.company)
                        .font(.title3)
                        .foregroundColor(.secondary)
                    
                    HStack(alignment: .bottom) {
                        Text(stock.formattedPrice)
                            .font(.system(size: 40, weight: .bold))
                        
                        Text(stock.formattedPercentChange)
                            .font(.headline)
                            .foregroundColor(stock.percentChange >= 0 ? .green : .red)
                            .padding(.bottom, 6)
                        
                        Spacer()
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.systemBackground))
                
                // Key Statistics
                VStack(alignment: .leading, spacing: 15) {
                    Text("Key Statistics")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 15) {
                        StatCard(title: "Volume", value: stock.formattedVolume)
                        StatCard(title: "Source", value: stock.source)
                        StatCard(title: "Symbol", value: stock.symbol)
                        StatCard(title: "Market Cap", value: "---") // Simulated
                    }
                    .padding(.horizontal)
                }
                
                // Trading Actions
                VStack(alignment: .leading, spacing: 15) {
                    Text("Trade Now")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    VStack(spacing: 12) {
                        BrokerButton(title: "Robinhood", color: Color(red: 0, green: 0.78, blue: 0), icon: "leaf.fill") {
                            openBroker(url: "https://robinhood.com/stocks/\(stock.symbol)")
                        }
                        
                        BrokerButton(title: "Charles Schwab", color: Color(red: 0, green: 0.35, blue: 0.53), icon: "building.columns.fill") {
                            openBroker(url: "https://www.schwab.com/public/schwab/client_home/symbol_lookup.html?symbol=\(stock.symbol)")
                        }
                    }
                    .padding(.horizontal)
                }
                
                // Placeholder for Chart
                VStack(alignment: .leading, spacing: 12) {
                    Text("Performance")
                        .font(.headline)
                    
                    RoundedRectangle(cornerRadius: 12)
                        .fill(LinearGradient(gradient: Gradient(colors: [Color.blue.opacity(0.1), Color.blue.opacity(0.05)]), startPoint: .top, endPoint: .bottom))
                        .frame(height: 200)
                        .overlay(
                            Text("Chart Coming Soon")
                                .foregroundColor(.secondary)
                        )
                }
                .padding()
                
                Spacer()
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(stock.symbol)
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func openBroker(url: String) {
        if let link = URL(string: url) {
            UIApplication.shared.open(link)
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(value)
                .font(.subheadline)
                .fontWeight(.bold)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(10)
    }
}
