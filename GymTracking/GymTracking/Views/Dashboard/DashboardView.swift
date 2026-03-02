import SwiftUI
import SwiftData
import UniformTypeIdentifiers

private enum WeekdayLabel {
    static let formatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "EEE"
        return f
    }()
}

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]

    @State private var showImport = false

    // Cached bounded data, refreshed on appear
    @State private var recentWorkouts: [Workout] = []
    @State private var recentDiet: [DietEntry] = []
    @State private var recentWeights: [WeightEntry] = []

    // Derived properties cached in state
    @State private var todaysWorkouts: [Workout] = []
    @State private var todaysDiet: [DietEntry] = []
    @State private var weekWorkouts: [Workout] = []
    @State private var todaysCaloriesConsumed: Int = 0
    @State private var todaysProtein: Double = 0
    @State private var todaysCarbs: Double = 0
    @State private var todaysFat: Double = 0
    @State private var latestWeight: Double? = nil
    @State private var weeklyCounts: [Int] = [0, 0, 0, 0, 0, 0, 0]

    // Profile editing state
    @State private var isEditingProfile = false
    @State private var editName = ""
    @State private var editAge = ""
    @State private var editWeight = ""
    @State private var editHeight = ""
    @State private var editCalorieGoal = ""
    @State private var editProteinGoal = ""
    
    // Stats
    @State private var totalWorkoutCount: Int = 0
    @State private var totalDietCount: Int = 0
    @State private var totalExerciseCount: Int = 0

    // Export
    @State private var showExportDialog = false
    @State private var exportDocument = CSVDocument(text: "")

    private var profile: UserProfile? { profiles.first }

    private func computeDerivedData() {
        let calendar = Calendar.current
        todaysWorkouts = recentWorkouts.filter { calendar.isDateInToday($0.date) }
        todaysDiet = recentDiet.filter { calendar.isDateInToday($0.date) }
        
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        weekWorkouts = recentWorkouts.filter { $0.date >= weekAgo }
        
        todaysCaloriesConsumed = todaysDiet.reduce(0) { $0 + $1.calories }
        todaysProtein = todaysDiet.reduce(0) { $0 + $1.protein }
        todaysCarbs = todaysDiet.reduce(0) { $0 + $1.carbs }
        todaysFat = todaysDiet.reduce(0) { $0 + $1.fat }
        latestWeight = recentWeights.first?.weight
        
        weeklyCounts = (0..<7).map { dayOffset in
            let date = calendar.date(byAdding: .day, value: -(6 - dayOffset), to: Date()) ?? Date()
            return weekWorkouts.filter { calendar.isDate($0.date, inSameDayAs: date) }.count
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    profileSection
                    statsGrid
                    macroSection
                    goalsSection
                    weeklyActivity
                    quickActions
                }
                .padding()
            }
            .background(AppTheme.background)
            .onAppear {
                ensureProfileExists()
                refreshBoundedData()
                fetchCounts()
                loadProfile()
            }
            .onChange(of: showImport) { _, isShowing in
                if !isShowing { fetchCounts(); refreshBoundedData() }
            }
            .sheet(isPresented: $showImport) { ImportView() }
            .fileExporter(isPresented: $showExportDialog, document: exportDocument, contentType: .commaSeparatedText, defaultFilename: "GymTracking_Workouts.csv") { _ in }
        }
    }

    // MARK: - Data Loading

    private func ensureProfileExists() {
        _ = ProfileService.ensureProfileExists(in: modelContext)
    }

    private func refreshBoundedData() {
        let calendar = Calendar.current
        let thirtyDaysAgo = calendar.date(byAdding: .day, value: -30, to: Date()) ?? Date()
        let ninetyDaysAgo = calendar.date(byAdding: .day, value: -90, to: Date()) ?? Date()

        let workoutDescriptor = FetchDescriptor<Workout>(
            predicate: #Predicate<Workout> { w in w.date >= thirtyDaysAgo },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        let dietDescriptor = FetchDescriptor<DietEntry>(
            predicate: #Predicate<DietEntry> { e in e.date >= thirtyDaysAgo },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        let weightDescriptor = FetchDescriptor<WeightEntry>(
            predicate: #Predicate<WeightEntry> { we in we.date >= ninetyDaysAgo },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )

        recentWorkouts = (try? modelContext.fetch(workoutDescriptor)) ?? []
        recentDiet = (try? modelContext.fetch(dietDescriptor)) ?? []
        recentWeights = (try? modelContext.fetch(weightDescriptor)) ?? []
        
        computeDerivedData()
    }

    private func fetchCounts() {
        totalWorkoutCount = (try? modelContext.fetchCount(FetchDescriptor<Workout>())) ?? 0
        totalDietCount = (try? modelContext.fetchCount(FetchDescriptor<DietEntry>())) ?? 0
        totalExerciseCount = (try? modelContext.fetchCount(FetchDescriptor<Exercise>())) ?? 0
    }

    private func loadProfile() {
        guard let p = profile else { return }
        editName = p.name
        editAge = p.age > 0 ? "\(p.age)" : ""
        editWeight = p.weight > 0 ? "\(Int(p.weight))" : ""
        editHeight = p.height > 0 ? "\(Int(p.height))" : ""
        editCalorieGoal = "\(p.dailyCalorieGoal)"
        editProteinGoal = "\(Int(p.dailyProteinGoal))"
    }

    private func saveProfile() {
        guard let p = profile else { return }
        p.name = editName
        p.age = Int(editAge) ?? 0
        p.weight = Double(editWeight) ?? 0
        p.height = Double(editHeight) ?? 0
        p.dailyCalorieGoal = Int(editCalorieGoal) ?? 2000
        p.dailyProteinGoal = Double(editProteinGoal) ?? 150
        isEditingProfile = false
    }

    // MARK: - Profile Section (merged from ProfileView)

    private var profileSection: some View {
        VStack(spacing: 16) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(AppTheme.electricBlue.opacity(0.2))
                        .frame(width: 56, height: 56)
                    Image(systemName: "person.fill")
                        .font(.system(size: 24))
                        .foregroundStyle(AppTheme.electricBlue)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(greeting)
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.textSecondary)
                    Text(profile.map { $0.name.isEmpty ? "Athlete" : $0.name } ?? "Athlete")
                        .font(.title2.bold())
                        .foregroundStyle(AppTheme.textPrimary)
                    if let p = profile, p.age > 0 {
                        Text("Age \(p.age) • \(Int(p.weight)) lbs")
                            .font(.caption).foregroundStyle(AppTheme.textMuted)
                    }
                }
                Spacer()
                Button(action: {
                    isEditingProfile.toggle()
                    if isEditingProfile { loadProfile() }
                }) {
                    Image(systemName: isEditingProfile ? "xmark.circle.fill" : "pencil.circle.fill")
                        .font(.title2)
                        .foregroundStyle(AppTheme.electricBlue)
                }
            }
            
            if isEditingProfile {
                VStack(spacing: 10) {
                    profileField("Name", text: $editName)
                    HStack(spacing: 10) {
                        profileField("Age", text: $editAge)
                        profileField("Weight (lbs)", text: $editWeight)
                    }
                    profileField("Height (in)", text: $editHeight)
                    HStack(spacing: 10) {
                        profileField("Cal Goal", text: $editCalorieGoal)
                        profileField("Protein Goal (g)", text: $editProteinGoal)
                    }
                    GradientButton(title: "Save Profile", icon: "checkmark", gradient: AppTheme.greenGradient) {
                        saveProfile()
                    }
                }
            }
        }
        .padding(18)
        .glassCard()
    }

    private func profileField(_ placeholder: String, text: Binding<String>) -> some View {
        TextField(placeholder, text: text)
            .textFieldStyle(.plain).foregroundStyle(AppTheme.textPrimary).font(.subheadline)
            .padding(10).background(AppTheme.cardBackgroundLight)
            .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good morning,"
        case 12..<17: return "Good afternoon,"
        case 17..<21: return "Good evening,"
        default: return "Hey there,"
        }
    }

    // MARK: - Stats

    private var statsGrid: some View {
        HStack(spacing: 8) {
            miniStatCard(icon: "fork.knife", value: "\(todaysCaloriesConsumed)", label: "Consumed", color: AppTheme.neonGreen)
            miniStatCard(icon: "scalemass.fill", value: latestWeight != nil ? String(format: "%.1f", latestWeight!) : "—", label: "Weight", color: AppTheme.electricBlue)
            miniStatCard(icon: "dumbbell.fill", value: "\(todaysWorkouts.count)", label: "Workouts", color: AppTheme.purple)
            miniStatCard(icon: "calendar", value: "\(weekWorkouts.count)", label: "This Week", color: AppTheme.amber)
        }
    }

    private func miniStatCard(icon: String, value: String, label: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption2)
                .foregroundStyle(color)
            Text(value)
                .font(.subheadline.bold())
                .foregroundStyle(AppTheme.textPrimary)
            Text(label)
                .font(.caption2)
                .foregroundStyle(AppTheme.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .glassCard()
    }

    // MARK: - Macros

    private var macroSection: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "Today's Macros", icon: "chart.pie.fill", color: AppTheme.neonGreen)
            HStack(spacing: 20) {
                MacroRingView(protein: todaysProtein, carbs: todaysCarbs, fat: todaysFat, size: 80)
                VStack(alignment: .leading, spacing: 8) {
                    macroRow(label: "Protein", value: todaysProtein, color: AppTheme.neonGreen)
                    macroRow(label: "Carbs", value: todaysCarbs, color: AppTheme.electricBlue)
                    macroRow(label: "Fat", value: todaysFat, color: AppTheme.amber)
                }
                Spacer()
            }
            .padding(16)
            .glassCard()
        }
    }

    private func macroRow(label: String, value: Double, color: Color) -> some View {
        HStack(spacing: 8) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(label).font(.subheadline).foregroundStyle(AppTheme.textSecondary)
            Spacer()
            Text("\(Int(value))g").font(.subheadline.bold()).foregroundStyle(AppTheme.textPrimary)
        }
    }

    // MARK: - Goals

    private var goalsSection: some View {
        HStack(spacing: 8) {
            miniStatCard(icon: "target", value: "\(profile?.dailyCalorieGoal ?? 2000)", label: "Cal Goal", color: AppTheme.hotPink)
            miniStatCard(icon: "target", value: "\(Int(profile?.dailyProteinGoal ?? 150))g", label: "Pro Goal", color: AppTheme.neonGreen)
        }
    }



    // MARK: - Weekly Activity

    private var weeklyActivity: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "Weekly Activity", icon: "chart.bar.fill", color: AppTheme.electricBlue)
            HStack(alignment: .bottom, spacing: 8) {
                ForEach(0..<7, id: \.self) { dayOffset in
                    let date = Calendar.current.date(byAdding: .day, value: -(6 - dayOffset), to: Date()) ?? Date()
                    let count = dayOffset < weeklyCounts.count ? weeklyCounts[dayOffset] : 0
                    VStack(spacing: 4) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(count > 0 ? AppTheme.electricBlue : AppTheme.cardBackgroundLight)
                            .frame(height: max(8, CGFloat(count) * 20))
                        Text(String(WeekdayLabel.formatter.string(from: date).prefix(2)))
                            .font(.caption2)
                            .foregroundStyle(AppTheme.textMuted)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 80)
            .padding(16)
            .glassCard()
        }
    }

    // MARK: - Quick Actions

    private var quickActions: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "Quick Actions", icon: "bolt.fill", color: AppTheme.amber)
            GradientButton(title: "Import CSV", icon: "doc.badge.plus", gradient: AppTheme.purpleGradient) {
                showImport = true
            }
            GradientButton(title: "Export Workouts (CSV)", icon: "square.and.arrow.up", gradient: AppTheme.greenGradient) {
                prepareExport()
            }
        }
    }

    // MARK: - Data Section (from ProfileView)

    private var dataSection: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "Data", icon: "square.and.arrow.down", color: AppTheme.electricBlue)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                miniStat(icon: "dumbbell.fill", value: "\(totalWorkoutCount)", label: "Workouts", color: AppTheme.electricBlue)
                miniStat(icon: "fork.knife", value: "\(totalDietCount)", label: "Meals", color: AppTheme.neonGreen)
                miniStat(icon: "figure.run", value: "\(totalExerciseCount)", label: "Exercises", color: AppTheme.amber)
            }
            GradientButton(title: "Import CSV", icon: "doc.badge.plus", gradient: AppTheme.purpleGradient) {
                showImport = true
            }
            GradientButton(title: "Export Workouts (CSV)", icon: "square.and.arrow.up", gradient: AppTheme.greenGradient) {
                prepareExport()
            }
        }
    }

    private func miniStat(icon: String, value: String, label: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon).font(.caption).foregroundStyle(color)
            Text(value).font(.subheadline.bold()).foregroundStyle(AppTheme.textPrimary)
            Text(label).font(.caption2).foregroundStyle(AppTheme.textMuted)
        }
        .frame(maxWidth: .infinity).padding(12).glassCard()
    }



    // MARK: - Export

    private func prepareExport() {
        let csvText = WorkoutCSVExporter.makeCSVText(in: modelContext)
        exportDocument = CSVDocument(text: csvText)
        showExportDialog = true
    }
}
