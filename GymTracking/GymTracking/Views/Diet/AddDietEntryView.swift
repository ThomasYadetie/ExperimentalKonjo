import SwiftUI
import SwiftData

struct AddDietEntryView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var date = Date()
    @State private var mealType = MealType.lunch
    @State private var foodName = ""
    @State private var calories = ""
    @State private var protein = ""
    @State private var carbs = ""
    @State private var fat = ""
    @State private var notes = ""
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        VStack(spacing: 14) {
                            SectionHeader(title: "Meal Info", icon: "fork.knife", color: AppTheme.neonGreen)
                            VStack(spacing: 12) {
                                DatePicker("Date", selection: $date, displayedComponents: .date)
                                    .tint(AppTheme.electricBlue).foregroundStyle(AppTheme.textPrimary)
                                HStack {
                                    Text("Meal").foregroundStyle(AppTheme.textPrimary)
                                    Spacer()
                                    Picker("Meal", selection: $mealType) {
                                        ForEach(MealType.allCases, id: \.self) { m in Text(m.rawValue).tag(m) }
                                    }.tint(AppTheme.electricBlue)
                                }
                                TextField("Food Name", text: $foodName)
                                    .textFieldStyle(.plain).foregroundStyle(AppTheme.textPrimary)
                                    .padding(12).background(AppTheme.cardBackgroundLight)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                            .padding(16).glassCard()
                        }
                        
                        VStack(spacing: 14) {
                            SectionHeader(title: "Nutrition", icon: "chart.bar.fill", color: AppTheme.electricBlue)
                            VStack(spacing: 12) {
                                nutritionField("Calories", text: $calories, unit: "kcal", color: AppTheme.hotPink)
                                nutritionField("Protein", text: $protein, unit: "g", color: AppTheme.neonGreen)
                                nutritionField("Carbs", text: $carbs, unit: "g", color: AppTheme.electricBlue)
                                nutritionField("Fat", text: $fat, unit: "g", color: AppTheme.amber)
                            }
                            .padding(16).glassCard()
                        }
                        
                        TextField("Notes (optional)", text: $notes, axis: .vertical)
                            .textFieldStyle(.plain).foregroundStyle(AppTheme.textPrimary)
                            .padding(12).background(AppTheme.cardBackgroundLight)
                            .clipShape(RoundedRectangle(cornerRadius: 10)).lineLimit(2...4)
                        
                        GradientButton(title: "Save Meal", icon: "checkmark.circle.fill", gradient: AppTheme.greenGradient) {
                            saveMeal()
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Add Meal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }.foregroundStyle(AppTheme.textSecondary)
                }
            }
        }
    }
    
    private func nutritionField(_ label: String, text: Binding<String>, unit: String, color: Color) -> some View {
        HStack {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(label).foregroundStyle(AppTheme.textPrimary)
            Spacer()
            TextField("0", text: text).keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                .foregroundStyle(AppTheme.textPrimary).frame(width: 80)
            Text(unit).font(.caption).foregroundStyle(AppTheme.textMuted).frame(width: 30)
        }
    }
    
    private func saveMeal() {
        let entry = DietEntry(
            date: date, mealType: mealType.rawValue, foodName: foodName,
            calories: Int(calories) ?? 0, protein: Double(protein) ?? 0,
            carbs: Double(carbs) ?? 0, fat: Double(fat) ?? 0, notes: notes
        )
        modelContext.insert(entry)
        dismiss()
    }
}
