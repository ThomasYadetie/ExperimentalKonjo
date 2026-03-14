import SwiftUI
import SwiftData

struct ImportView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var profiles: [UserProfile]
    @State private var importType: CSVImporter.ImportType = .workout
    @State private var showFilePicker = false
    @State private var importResult: CSVImporter.ImportResult?
    @State private var isImporting = false
    @State private var showResult = false
    
    private var lang: String {
        profiles.first?.preferredLanguage ?? "en"
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()
                
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Image(systemName: "doc.text.fill")
                            .font(.system(size: 48))
                            .foregroundStyle(AppTheme.electricBlue)
                        Text("import_csv_btn".localized(lang))
                            .font(.title2.bold())
                            .foregroundStyle(AppTheme.textPrimary)
                        Text("import_instruction".localized(lang))
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 20)
                    
                    // Type Selector
                    VStack(spacing: 12) {
                        SectionHeader(title: "type_picker_label".localized(lang), icon: "arrow.down.doc.fill", color: AppTheme.electricBlue)
                        Picker("type_picker_label".localized(lang), selection: $importType) {
                            Text("workouts_title".localized(lang)).tag(CSVImporter.ImportType.workout)
                            Text("meals_title".localized(lang)).tag(CSVImporter.ImportType.diet)
                        }
                        .pickerStyle(.segmented)
                    }
                    .padding(.horizontal)
                    
                    // Expected Format
                    VStack(alignment: .leading, spacing: 8) {
                        SectionHeader(title: "expected_columns_header".localized(lang), icon: "tablecells", color: AppTheme.neonGreen)
                        
                        if case .workout = importType {
                            ForEach(["date_format_hint".localized(lang), "type_picker_label".localized(lang), "sets_label".localized(lang), "reps_label".localized(lang), "weight_label".localized(lang), "difficulty_label".localized(lang)], id: \.self) { col in
                                columnRow(col)
                            }
                        } else {
                            ForEach(["date_format_hint".localized(lang), "food_label".localized(lang), "type_picker_label".localized(lang), "calories_label".localized(lang), "protein_label".localized(lang), "carbs_label".localized(lang), "fat_label".localized(lang)], id: \.self) { col in
                                columnRow(col)
                            }
                        }
                    }
                    .padding(16)
                    .glassCard()
                    .padding(.horizontal)
                    
                    Spacer()
                    
                    // Import Button
                    GradientButton(
                        title: "import_csv_btn".localized(lang),
                        icon: "folder.fill",
                        gradient: AppTheme.blueGradient
                    ) {
                        showFilePicker = true
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                }
                .overlay {
                    if isImporting {
                        Color.black.opacity(0.4).ignoresSafeArea()
                        ProgressView().tint(.white).scaleEffect(1.2)
                    }
                }
                .allowsHitTesting(!isImporting)
            }
            .navigationTitle("import_csv_btn".localized(lang))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("cancel_btn".localized(lang)) { dismiss() }
                        .foregroundStyle(AppTheme.textSecondary)
                }
            }
            .fileImporter(
                isPresented: $showFilePicker,
                allowedContentTypes: [.commaSeparatedText, .plainText],
                allowsMultipleSelection: false
            ) { result in
                handleFileImport(result)
            }
            .alert("Import Complete", isPresented: $showResult) {
                Button("OK") { dismiss() }
            } message: {
                if let r = importResult {
                    if importType == .workout {
                        Text("\(r.successCount) \("success_import_msg".localized(lang)) \(r.workoutCount) \("success_workouts_msg".localized(lang)).\(r.errorCount > 0 ? " \(r.errorCount) errors." : "")")
                    } else {
                        Text("\(r.successCount) \("success_diet_msg".localized(lang)).\(r.errorCount > 0 ? " \(r.errorCount) errors." : "")")
                    }
                }
            }
        }
    }
    
    private func columnRow(_ name: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(AppTheme.neonGreen)
                .font(.caption)
            Text(name)
                .font(.subheadline)
                .foregroundStyle(AppTheme.textPrimary)
        }
    }
    
    private func handleFileImport(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { return }
            guard url.startAccessingSecurityScopedResource() else { return }
            isImporting = true
            Task.detached(priority: .userInitiated) {
                let content = try? String(contentsOf: url, encoding: .utf8)
                await MainActor.run {
                    url.stopAccessingSecurityScopedResource()
                    isImporting = false
                    if let content {
                        switch importType {
                        case .workout:
                            importResult = CSVImporter.importWorkouts(from: content, context: modelContext)
                        case .diet:
                            importResult = CSVImporter.importDiet(from: content, context: modelContext)
                        }
                    } else {
                        importResult = CSVImporter.ImportResult(successCount: 0, workoutCount: 0, errorCount: 1, errors: ["Could not read file"])
                    }
                    showResult = true
                }
            }
        case .failure:
            break
        }
    }
}
