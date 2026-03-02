import SwiftUI
import SwiftData

struct ImportView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var importType: CSVImporter.ImportType = .workout
    @State private var showFilePicker = false
    @State private var importResult: CSVImporter.ImportResult?
    @State private var isImporting = false
    @State private var showResult = false
    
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
                        Text("Import CSV from Gemini")
                            .font(.title2.bold())
                            .foregroundStyle(AppTheme.textPrimary)
                        Text("Select a CSV file exported from Gemini to import your workout or diet data.")
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 20)
                    
                    // Type Selector
                    VStack(spacing: 12) {
                        SectionHeader(title: "Import Type", icon: "arrow.down.doc.fill", color: AppTheme.electricBlue)
                        Picker("Import Type", selection: $importType) {
                            Text("Workouts").tag(CSVImporter.ImportType.workout)
                            Text("Diet").tag(CSVImporter.ImportType.diet)
                        }
                        .pickerStyle(.segmented)
                    }
                    .padding(.horizontal)
                    
                    // Expected Format
                    VStack(alignment: .leading, spacing: 8) {
                        SectionHeader(title: "Expected Columns", icon: "tablecells", color: AppTheme.neonGreen)
                        
                        if case .workout = importType {
                            ForEach(["Date", "Exercise Type", "Sets", "Reps", "Weight (lbs)", "Difficulty (1-10)"], id: \.self) { col in
                                columnRow(col)
                            }
                        } else {
                            ForEach(["Date", "Food / Item", "Meal Type", "Calories", "Protein", "Carbs", "Fat"], id: \.self) { col in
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
                        title: "Select CSV File",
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
            .navigationTitle("Import")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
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
                    Text("\(r.successCount) items imported successfully.\(r.errorCount > 0 ? " \(r.errorCount) errors." : "")")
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
                        importResult = CSVImporter.ImportResult(successCount: 0, errorCount: 1, errors: ["Could not read file"])
                    }
                    showResult = true
                }
            }
        case .failure:
            break
        }
    }
}
