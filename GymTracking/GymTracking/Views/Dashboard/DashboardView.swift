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

    private var lang: String {
        profile?.preferredLanguage ?? "en"
    }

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
                    dataSection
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
            .fullScreenCover(isPresented: Binding(
                get: { profile != nil && !profile!.hasCompletedOnboarding },
                set: { _ in }
            )) {
                if let p = profile {
                    OnboardingView(profile: p)
                }
            }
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
        do {
            try modelContext.save()
        } catch {
            #if DEBUG
            print("[DashboardView] Failed to save profile: \(error)")
            #endif
        }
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
                    Text(greeting(lang: lang))
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.textSecondary)
                    Text(profile.map { $0.name.isEmpty ? "athlete_name".localized(lang) : $0.name } ?? "athlete_name".localized(lang))
                        .font(.title2.bold())
                        .foregroundStyle(AppTheme.textPrimary)
                    if let p = profile, p.age > 0 {
                        Text("\("age_placeholder".localized(lang)) \(p.age) • \(Int(p.weight)) \("weight_label".localized(lang))")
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
                    profileField("name_placeholder".localized(lang), text: $editName)
                    HStack(spacing: 10) {
                        profileField("age_placeholder".localized(lang), text: $editAge)
                        profileField("weight_placeholder".localized(lang), text: $editWeight)
                    }
                    profileField("height_placeholder".localized(lang), text: $editHeight)
                    HStack(spacing: 10) {
                        profileField("cal_goal_placeholder".localized(lang), text: $editCalorieGoal)
                        profileField("pro_goal_placeholder".localized(lang), text: $editProteinGoal)
                    }
                    
                    // Moved Language Toggle
                    if let p = profile {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Language")
                                .font(.caption).foregroundStyle(AppTheme.textMuted)
                            HStack(spacing: 12) {
                                ForEach(Language.allCases, id: \.self) { l in
                                    Button(action: { 
                                        p.preferredLanguage = l.rawValue
                                        do {
                                            try modelContext.save()
                                        } catch {
                                            #if DEBUG
                                            print("[DashboardView] Failed to save language: \(error)")
                                            #endif
                                        }
                                        refreshBoundedData()
                                    }) {
                                        Text(l.displayName)
                                            .font(.subheadline.bold())
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 8)
                                            .background(p.preferredLanguage == l.rawValue ? AppTheme.electricBlue : AppTheme.cardBackgroundLight)
                                            .foregroundStyle(p.preferredLanguage == l.rawValue ? .white : AppTheme.textSecondary)
                                            .clipShape(Capsule())
                                    }
                                }
                            }
                        }
                        .padding(.vertical, 4)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    GradientButton(title: "save_profile_btn".localized(lang), icon: "checkmark", gradient: AppTheme.greenGradient) {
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

    private func greeting(lang: String) -> String {
        let hour = Calendar.current.component(.hour, from: Date())
        if lang == "am" {
            switch hour {
            case 5..<12: return "እንደምን አደሩ"
            case 12..<17: return "እንደምን ዋሉ"
            case 17..<21: return "እንደምን አመሹ"
            default: return "ሰላም"
            }
        } else {
            switch hour {
            case 5..<12: return "Good morning,"
            case 12..<17: return "Good afternoon,"
            case 17..<21: return "Good evening,"
            default: return "Hey there,"
            }
        }
    }

    // MARK: - Stats

    private var statsGrid: some View {
        HStack(spacing: 8) {
            miniStatCard(icon: "fork.knife", value: "\(todaysCaloriesConsumed)", label: "consumed_title".localized(lang), color: AppTheme.neonGreen)
            miniStatCard(icon: "scalemass.fill", value: latestWeight != nil ? String(format: "%.1f", latestWeight!) : "—", label: "weight_title".localized(lang), color: AppTheme.electricBlue)
            miniStatCard(icon: "dumbbell.fill", value: "\(todaysWorkouts.count)", label: "workouts_title".localized(lang), color: AppTheme.purple)
            miniStatCard(icon: "calendar", value: "\(weekWorkouts.count)", label: "this_week_title".localized(lang), color: AppTheme.amber)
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
            SectionHeader(title: "today_macros_title".localized(lang), icon: "chart.pie.fill", color: AppTheme.neonGreen)
            HStack(spacing: 20) {
                MacroRingView(protein: todaysProtein, carbs: todaysCarbs, fat: todaysFat, size: 80)
                VStack(alignment: .leading, spacing: 8) {
                    macroRow(label: "protein_label".localized(lang), value: todaysProtein, color: AppTheme.neonGreen)
                    macroRow(label: "carbs_label".localized(lang), value: todaysCarbs, color: AppTheme.electricBlue)
                    macroRow(label: "fat_label".localized(lang), value: todaysFat, color: AppTheme.amber)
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
            miniStatCard(icon: "target", value: "\(profile?.dailyCalorieGoal ?? 2000)", label: "cal_goal_title".localized(lang), color: AppTheme.hotPink)
            miniStatCard(icon: "target", value: "\(Int(profile?.dailyProteinGoal ?? 150))g", label: "pro_goal_title".localized(lang), color: AppTheme.neonGreen)
        }
    }



    // MARK: - Weekly Activity

    private var weeklyActivity: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "weekly_activity_title".localized(lang), icon: "chart.bar.fill", color: AppTheme.electricBlue)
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
            SectionHeader(title: "quick_actions_title".localized(lang), icon: "bolt.fill", color: AppTheme.amber)
            GradientButton(title: "import_csv_btn".localized(lang), icon: "doc.badge.plus", gradient: AppTheme.purpleGradient) {
                showImport = true
            }
            GradientButton(title: "export_workouts_btn".localized(lang), icon: "square.and.arrow.up", gradient: AppTheme.greenGradient) {
                prepareExport()
            }
        }
    }

    // MARK: - Data Section (from ProfileView)

    private var dataSection: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "all_time_stats".localized(lang), icon: "square.and.arrow.down", color: AppTheme.electricBlue)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                miniStat(icon: "dumbbell.fill", value: "\(totalWorkoutCount)", label: "workouts_title".localized(lang), color: AppTheme.electricBlue)
                miniStat(icon: "fork.knife", value: "\(totalDietCount)", label: "meals_title".localized(lang), color: AppTheme.neonGreen)
                miniStat(icon: "figure.run", value: "\(totalExerciseCount)", label: "exercises_title".localized(lang), color: AppTheme.amber)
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

struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext
    let profile: UserProfile
    
    @State private var selectedLanguage: String = "en"
    @State private var showingTip = false
    
    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()
            
            VStack(spacing: 40) {
                Spacer()
                
                // Icon & Title
                VStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(AppTheme.electricBlue.opacity(0.2))
                            .frame(width: 100, height: 100)
                        Image(systemName: "globe")
                            .font(.system(size: 50))
                            .foregroundStyle(AppTheme.electricBlue)
                    }
                    
                    Text(selectedLanguage == "am" ? "ቋንቋ ይምረጡ" : "Choose Your Language")
                        .font(.largeTitle.bold())
                        .foregroundStyle(AppTheme.textPrimary)
                    
                    Text(selectedLanguage == "am" ? "የጂም ትራኪንግ አፕሊኬሽንን ለመጠቀም የሚመርጡትን ቋንቋ ይምረጡ።" : "Select your preferred language to start using the GymTracking app.")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
                
                // Language Selection Buttons
                VStack(spacing: 16) {
                    languageButton(title: "English", code: "en")
                    languageButton(title: "አማርኛ", code: "am")
                }
                .padding(.horizontal, 20)
                
                Spacer()
                
                // Tip & Continue
                VStack(spacing: 20) {
                    if showingTip {
                        Text(selectedLanguage == "am" ? "ጠቃሚ ምክር: ቋንቋውን በኋላ ላይ በዳሽቦርድ ፕሮፋይል ክፍል ውስጥ መቀየር ይችላሉ።" : "Tip: You can change the language later in the Dashboard profile section.")
                            .font(.caption)
                            .foregroundStyle(AppTheme.textMuted)
                            .transition(.opacity)
                    }
                    
                    GradientButton(
                        title: selectedLanguage == "am" ? "ቀጥል" : "Continue",
                        icon: "arrow.right",
                        gradient: AppTheme.blueGradient
                    ) {
                        finishOnboarding()
                    }
                }
            }
            .padding()
        }
        .onAppear {
            selectedLanguage = profile.preferredLanguage
            withAnimation(.easeIn.delay(1.0)) {
                showingTip = true
            }
        }
    }
    
    private func languageButton(title: String, code: String) -> some View {
        Button {
            withAnimation(.spring()) {
                selectedLanguage = code
                profile.preferredLanguage = code
            }
        } label: {
            HStack {
                Text(title)
                    .font(.headline)
                Spacer()
                if selectedLanguage == code {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(AppTheme.electricBlue)
                }
            }
            .padding(20)
            .background(selectedLanguage == code ? AppTheme.electricBlue.opacity(0.15) : AppTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 15))
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(selectedLanguage == code ? AppTheme.electricBlue : Color.white.opacity(0.1), lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
    
    private func finishOnboarding() {
        withAnimation {
            profile.hasCompletedOnboarding = true
            try? modelContext.save()
        }
    }
}
