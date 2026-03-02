import SwiftUI

struct StockRowView: View {
    let stock: StockGainer
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(stock.symbol)
                    .font(.headline)
                    .foregroundColor(.primary)
                Text(stock.company)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(stock.formattedPrice)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Text(stock.formattedPercentChange)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(stock.percentChange >= 0 ? Color.green.opacity(0.15) : Color.red.opacity(0.15))
                    .foregroundColor(stock.percentChange >= 0 ? .green : .red)
                    .cornerRadius(6)
            }
        }
        .padding(.vertical, 4)
    }
}
