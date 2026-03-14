import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct CSVDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.commaSeparatedText] }
    var text: String
    
    init(text: String = "") {
        self.text = text
    }
    
    init(configuration: ReadConfiguration) throws {
        if let data = configuration.file.regularFileContents {
            text = String(decoding: data, as: UTF8.self)
        } else {
            text = ""
        }
    }
    
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        let data = text.data(using: .utf8)!
        return .init(regularFileWithContents: data)
    }
}
struct ProfileView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]
    @State private var showImport = false
    @State private var workoutCount: Int = 0
    @State private var dietCount: Int = 0
    @State private var exerciseCount: Int = 0

    private var profile: UserProfile? { profiles.first }

    @State private var name = ""
    @State private var age = ""
    @State private var weight = ""
    @State private var height = ""
    @State private var calorieGoal = ""
    @State private var proteinGoal = ""
    @State private var isEditing = false
    @State private var showExportDialog = false
    @State private var exportDocument = CSVDocument(text: "")

    private var lang: String {
        profile?.preferredLanguage ?? "en"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        profileHeader
                        statsOverview
                        goalsSection
                        importSection
                    }
                    .padding()
                }
            }
            .navigationTitle("dashboard_tab".localized(lang))
            .onAppear {
                ensureProfileExists()
                loadProfile()
                fetchCounts()
            }
            .onChange(of: showImport) { _, isShowing in
                if !isShowing { fetchCounts() }
            }
            .sheet(isPresented: $showImport) { ImportView() }
        }
    }

    /// Create default profile once if none exists (avoids inserting in computed property).
    private func ensureProfileExists() {
        _ = ProfileService.ensureProfileExists(in: modelContext)
    }

    private func fetchCounts() {
        workoutCount = (try? modelContext.fetchCount(FetchDescriptor<Workout>())) ?? 0
        dietCount = (try? modelContext.fetchCount(FetchDescriptor<DietEntry>())) ?? 0
        exerciseCount = (try? modelContext.fetchCount(FetchDescriptor<Exercise>())) ?? 0
    }

    private var profileHeader: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(AppTheme.electricBlue.opacity(0.2))
                    .frame(width: 80, height: 80)
                Image(systemName: "person.fill")
                    .font(.system(size: 36))
                    .foregroundStyle(AppTheme.electricBlue)
            }

            if isEditing {
                VStack(spacing: 10) {
                    profileField("Name", text: $name)
                    HStack(spacing: 10) {
                        profileField("Age", text: $age)
                        profileField("Weight (lbs)", text: $weight)
                    }
                    profileField("Height (in)", text: $height)
                    HStack(spacing: 10) {
                        profileField("Cal Goal", text: $calorieGoal)
                        profileField("Protein Goal (g)", text: $proteinGoal)
                    }
                    HStack(spacing: 12) {
                        GradientButton(title: "Save", icon: "checkmark", gradient: AppTheme.greenGradient) {
                            saveProfile()
                        }
                        Button("Cancel") { isEditing = false; loadProfile() }
                            .foregroundStyle(AppTheme.textSecondary)
                    }
                }
            } else {
                VStack(spacing: 4) {
                    Text(profile.map { $0.name.isEmpty ? "athlete_name".localized(lang) : $0.name } ?? "athlete_name".localized(lang))
                        .font(.title2.bold()).foregroundStyle(AppTheme.textPrimary)
                    if let p = profile, p.age > 0 {
                        Text("\("age_placeholder".localized(lang)) \(p.age) • \(Int(p.weight)) lbs")
                            .font(.subheadline).foregroundStyle(AppTheme.textSecondary)
                    }
                }
                Button(action: { isEditing = true }) {
                    Label("edit_workout_btn".localized(lang), systemImage: "pencil")
                        .font(.caption).foregroundStyle(AppTheme.electricBlue)
                }
            }
        }
        .frame(maxWidth: .infinity).padding(20).glassCard()
    }

    private func profileField(_ placeholder: String, text: Binding<String>) -> some View {
        TextField(placeholder, text: text)
            .textFieldStyle(.plain).foregroundStyle(AppTheme.textPrimary).font(.subheadline)
            .padding(10).background(AppTheme.cardBackgroundLight)
            .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private var statsOverview: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "All-Time Stats", icon: "chart.xyaxis.line", color: AppTheme.purple)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                StatCard(icon: "dumbbell.fill", value: "\(workoutCount)", label: "Total Workouts", color: AppTheme.electricBlue)
                StatCard(icon: "fork.knife", value: "\(dietCount)", label: "Meals Logged", color: AppTheme.neonGreen)
                StatCard(icon: "figure.run", value: "\(exerciseCount)", label: "Exercises", color: AppTheme.amber)
            }
        }
    }

    private var goalsSection: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "Daily Goals", icon: "target", color: AppTheme.amber)
            HStack(spacing: 12) {
                goalCard("Calories", value: profile?.dailyCalorieGoal ?? 2000, unit: "kcal", color: AppTheme.hotPink)
                goalCard("Protein", value: Int(profile?.dailyProteinGoal ?? 150), unit: "g", color: AppTheme.neonGreen)
            }
        }
    }

    private func goalCard(_ label: String, value: Int, unit: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Text("\(value)").font(.title2.bold()).foregroundStyle(color)
            Text("\(unit)").font(.caption).foregroundStyle(AppTheme.textMuted)
            Text(label).font(.caption2).foregroundStyle(AppTheme.textSecondary)
        }
        .frame(maxWidth: .infinity).padding(16).glassCard()
    }

    private var importSection: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "Data", icon: "square.and.arrow.down", color: AppTheme.electricBlue)
            GradientButton(title: "Import CSV from Gemini", icon: "doc.badge.plus", gradient: AppTheme.blueGradient) {
                showImport = true
            }
            GradientButton(title: "Export Workouts (CSV)", icon: "square.and.arrow.up", gradient: AppTheme.greenGradient) {
                prepareExport()
            }
        }
        .fileExporter(isPresented: $showExportDialog, document: exportDocument, contentType: .commaSeparatedText, defaultFilename: "GymTracking_Workouts.csv") { _ in }
    }

    private func prepareExport() {
        let csvText = WorkoutCSVExporter.makeCSVText(in: modelContext)
        exportDocument = CSVDocument(text: csvText)
        showExportDialog = true
    }

    private func loadProfile() {
        guard let p = profile else { return }
        name = p.name
        age = p.age > 0 ? "\(p.age)" : ""
        weight = p.weight > 0 ? "\(Int(p.weight))" : ""
        height = p.height > 0 ? "\(Int(p.height))" : ""
        calorieGoal = "\(p.dailyCalorieGoal)"
        proteinGoal = "\(Int(p.dailyProteinGoal))"
    }

    private func saveProfile() {
        guard let p = profile else { return }
        p.name = name
        p.age = Int(age) ?? 0
        p.weight = Double(weight) ?? 0
        p.height = Double(height) ?? 0
        p.dailyCalorieGoal = Int(calorieGoal) ?? 2000
        p.dailyProteinGoal = Double(proteinGoal) ?? 150
        isEditing = false
    }
}
