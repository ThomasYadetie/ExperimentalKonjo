import SwiftUI

struct DietDetailView: View {
    let entry: DietEntry
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header
                VStack(spacing: 12) {
                    Text(entry.foodName)
                        .font(.title.bold()).foregroundStyle(AppTheme.textPrimary)
                    HStack(spacing: 16) {
                        Label(entry.mealType, systemImage: "fork.knife")
                        Label(entry.date.formatted(.dateTime.month(.abbreviated).day()), systemImage: "calendar")
                    }
                    .font(.subheadline).foregroundStyle(AppTheme.textSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(20).glassCard()
                
                // Calories
                VStack(spacing: 8) {
                    Text("\(entry.calories)")
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.hotPink)
                    Text("Calories")
                        .font(.subheadline).foregroundStyle(AppTheme.textSecondary)
                }
                .frame(maxWidth: .infinity).padding(20).glassCard()
                
                // Macros
                VStack(spacing: 16) {
                    SectionHeader(title: "Macronutrients", icon: "chart.pie.fill", color: AppTheme.neonGreen)
                    HStack(spacing: 20) {
                        MacroRingView(protein: entry.protein, carbs: entry.carbs, fat: entry.fat, size: 100)
                        VStack(alignment: .leading, spacing: 12) {
                            macroDetail("Protein", value: entry.protein, color: AppTheme.neonGreen)
                            macroDetail("Carbs", value: entry.carbs, color: AppTheme.electricBlue)
                            macroDetail("Fat", value: entry.fat, color: AppTheme.amber)
                        }
                        Spacer()
                    }
                }
                .padding(20).glassCard()
                
                if !entry.notes.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        SectionHeader(title: "Notes", icon: "note.text", color: AppTheme.textSecondary)
                        Text(entry.notes).font(.body).foregroundStyle(AppTheme.textSecondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading).padding(20).glassCard()
                }
            }
            .padding()
        }
        .background(AppTheme.background)
        .navigationTitle("Meal Detail")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func macroDetail(_ label: String, value: Double, color: Color) -> some View {
        HStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 2).fill(color).frame(width: 4, height: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(label).font(.caption).foregroundStyle(AppTheme.textMuted)
                Text("\(Int(value))g").font(.headline).foregroundStyle(AppTheme.textPrimary)
            }
        }
    }
}
