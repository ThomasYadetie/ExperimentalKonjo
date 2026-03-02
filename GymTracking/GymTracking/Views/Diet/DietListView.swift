import SwiftUI
import SwiftData

struct DietListView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var selectedDate = Date()
    @State private var showAddEntry = false
    @State private var filteredEntries: [DietEntry] = []
    @State private var showLogWeight = false
    @State private var newWeight: String = ""

    private var totalCalories: Int { filteredEntries.reduce(0) { $0 + $1.calories } }
    private var totalProtein: Double { filteredEntries.reduce(0) { $0 + $1.protein } }
    private var totalCarbs: Double { filteredEntries.reduce(0) { $0 + $1.carbs } }
    private var totalFat: Double { filteredEntries.reduce(0) { $0 + $1.fat } }

    private var groupedByMeal: [String: [DietEntry]] {
        Dictionary(grouping: filteredEntries) { $0.mealType }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        datePicker
                        dailySummary
                        
                        GradientButton(title: "Log Body Weight", icon: "scalemass.fill", gradient: AppTheme.blueGradient) {
                            showLogWeight = true
                        }
                        
                        if filteredEntries.isEmpty {
                            EmptyStateView(icon: "fork.knife", title: "No Meals Logged", subtitle: "Import a diet CSV or add meals manually.")
                        } else {
                            mealsList
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Diet")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { showAddEntry = true }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(AppTheme.neonGreen).font(.title3)
                    }
                }
            }
            .task(id: selectedDate) { fetchEntriesForSelectedDate() }
            .sheet(isPresented: $showAddEntry) {
                AddDietEntryView()
            }
            .sheet(isPresented: $showLogWeight) {
                logWeightSheet
            }
            .onChange(of: showAddEntry) { _, isShowing in
                if !isShowing { fetchEntriesForSelectedDate() }
            }
        }
    }

    private func fetchEntriesForSelectedDate() {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: selectedDate)
        guard let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) else { return }
        let descriptor = FetchDescriptor<DietEntry>(
            predicate: #Predicate<DietEntry> { e in e.date >= startOfDay && e.date < endOfDay },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        filteredEntries = (try? modelContext.fetch(descriptor)) ?? []
    }

    private var datePicker: some View {
        DatePicker("Date", selection: $selectedDate, displayedComponents: .date)
            .datePickerStyle(.compact)
            .tint(AppTheme.electricBlue)
            .foregroundStyle(AppTheme.textPrimary)
            .padding(12).glassCard()
    }

    private var dailySummary: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "Daily Summary", icon: "chart.pie.fill", color: AppTheme.neonGreen)
            HStack(spacing: 16) {
                MacroRingView(protein: totalProtein, carbs: totalCarbs, fat: totalFat, size: 70)
                VStack(alignment: .leading, spacing: 6) {
                    summaryRow("Calories", value: "\(totalCalories) kcal", color: AppTheme.hotPink)
                    summaryRow("Protein", value: "\(Int(totalProtein))g", color: AppTheme.neonGreen)
                    summaryRow("Carbs", value: "\(Int(totalCarbs))g", color: AppTheme.electricBlue)
                    summaryRow("Fat", value: "\(Int(totalFat))g", color: AppTheme.amber)
                }
                Spacer()
            }
            .padding(16).glassCard()
        }
    }

    private func summaryRow(_ label: String, value: String, color: Color) -> some View {
        HStack(spacing: 6) {
            Circle().fill(color).frame(width: 6, height: 6)
            Text(label).font(.caption).foregroundStyle(AppTheme.textSecondary)
            Spacer()
            Text(value).font(.caption.bold()).foregroundStyle(AppTheme.textPrimary)
        }
    }

    private var mealsList: some View {
        VStack(spacing: 16) {
            ForEach(MealType.allCases, id: \.self) { meal in
                if let entries = groupedByMeal[meal.rawValue], !entries.isEmpty {
                    VStack(spacing: 10) {
                        SectionHeader(title: meal.rawValue, icon: meal.icon, color: meal.color)
                        ForEach(entries) { entry in
                            NavigationLink(destination: DietDetailView(entry: entry)) {
                                dietEntryRow(entry)
                            }
                        }
                    }
                }
            }
        }
    }

    private func dietEntryRow(_ entry: DietEntry) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.foodName).font(.subheadline.bold()).foregroundStyle(AppTheme.textPrimary)
                HStack(spacing: 8) {
                    Text("P:\(Int(entry.protein))g").foregroundStyle(AppTheme.neonGreen)
                    Text("C:\(Int(entry.carbs))g").foregroundStyle(AppTheme.electricBlue)
                    Text("F:\(Int(entry.fat))g").foregroundStyle(AppTheme.amber)
                }
                .font(.caption2)
            }
            Spacer()
            Text("\(entry.calories) cal").font(.subheadline.bold()).foregroundStyle(AppTheme.hotPink)
        }
        .padding(12).glassCard()
    }

    // MARK: - Log Weight Sheet
    
    private var logWeightSheet: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()
                VStack(spacing: 24) {
                    VStack(spacing: 8) {
                        Text("Log Weight").font(.title2.bold()).foregroundStyle(AppTheme.textPrimary)
                        Text("Track your progress over time").font(.subheadline).foregroundStyle(AppTheme.textMuted)
                    }

                    HStack {
                        TextField("0.0", text: $newWeight)
                            .keyboardType(.decimalPad)
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                            .multilineTextAlignment(.center)
                        Text("lbs").font(.title2.bold()).foregroundStyle(AppTheme.electricBlue)
                    }
                    .padding(30).glassCard()

                    GradientButton(title: "Save Weight", icon: "checkmark.circle.fill", gradient: AppTheme.blueGradient) {
                        if let w = Double(newWeight) {
                            let entry = WeightEntry(weight: w)
                            modelContext.insert(entry)
                            showLogWeight = false
                            newWeight = ""
                        }
                    }
                    Spacer()
                }
                .padding()
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { showLogWeight = false }
                }
            }
        }
    }
}
