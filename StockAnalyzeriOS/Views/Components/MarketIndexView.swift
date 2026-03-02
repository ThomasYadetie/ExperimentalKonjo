import SwiftUI

struct MarketIndexView: View {
    let index: MarketIndex
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(index.name)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(index.formattedPrice)
                .font(.headline)
            
            Text(index.formattedChange)
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(index.change >= 0 ? .green : .red)
        }
        .frame(width: 120)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}
