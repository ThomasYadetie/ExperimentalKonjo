import SwiftUI
import SwiftData
import Charts

struct ProgressView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]
    @State private var selectedSplit: SplitType = .push
    @State private var workouts: [Workout] = []
    @Query(sort: \WeightEntry.date, order: .forward) private var weightEntries: [WeightEntry]

    private func fetchWorkoutsForSplit() {
        let splitRaw = selectedSplit.rawValue
        let descriptor = FetchDescriptor<Workout>(
            predicate: #Predicate<Workout> { w in w.splitType == splitRaw },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        workouts = (try? modelContext.fetch(descriptor)) ?? []
    }

    // Get unique exercise names across all workouts of this split (Set for O(1) uniqueness)
    private var exerciseNames: [String] {
        var seen = Set<String>()
        var names: [String] = []
        for workout in workouts {
            for exercise in workout.exercises {
                if seen.insert(exercise.name).inserted {
                    names.append(exercise.name)
                }
            }
        }
        return names
    }
    
    private var lang: String {
        profiles.first?.preferredLanguage ?? "en"
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        weightTrendSection
                        splitPicker
                        
                        if workouts.isEmpty {
                            EmptyStateView(
                                icon: "chart.line.uptrend.xyaxis",
                                title: "\("no_workouts_found".localized(lang)) (\(selectedSplit.rawValue))",
                                subtitle: "keep_working_tip".localized(lang)
                            )
                        } else {
                            summaryCards
                            sessionComparison
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("progress_title".localized(lang))
            .task(id: selectedSplit) { fetchWorkoutsForSplit() }
        }
    }
    
    // MARK: - Weight Trend
    private var weightTrendSection: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "weight_trend".localized(lang), icon: "scalemass.fill", color: AppTheme.electricBlue)
            
            if weightEntries.isEmpty {
                Text("log_weight_tip".localized(lang))
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textMuted)
                    .frame(maxWidth: .infinity)
                    .padding(30)
                    .glassCard()
            } else {
                VStack(alignment: .leading, spacing: 16) {
                    chartHeader
                    
                    Chart {
                        ForEach(weightEntries) { entry in
                            LineMark(
                                x: .value("Date", entry.date),
                                y: .value("Weight", entry.weight)
                            )
                            .foregroundStyle(AppTheme.electricBlue)
                            .interpolationMethod(.catmullRom)
                            
                            AreaMark(
                                x: .value("Date", entry.date),
                                y: .value("Weight", entry.weight)
                            )
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [AppTheme.electricBlue.opacity(0.2), .clear],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .interpolationMethod(.catmullRom)
                        }
                    }
                    .frame(height: 180)
                    .chartXAxis {
                        AxisMarks(values: .stride(by: .day)) { _ in
                            AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5)).foregroundStyle(Color.white.opacity(0.05))
                            AxisValueLabel(format: .dateTime.month(.abbreviated).day(), centered: true)
                                .foregroundStyle(AppTheme.textMuted)
                        }
                    }
                    .chartYAxis {
                        AxisMarks { value in
                            AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5)).foregroundStyle(Color.white.opacity(0.05))
                            AxisValueLabel().foregroundStyle(AppTheme.textMuted)
                        }
                    }
                }
                .padding(16)
                .glassCard()
            }
        }
    }
    
    private var chartHeader: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 4) {
                Text("current_label".localized(lang)).font(.caption).foregroundStyle(AppTheme.textMuted)
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(String(format: "%.1f", weightEntries.last?.weight ?? 0))
                        .font(.title2.bold())
                        .foregroundStyle(AppTheme.textPrimary)
                    Text("lbs").font(.caption).foregroundStyle(AppTheme.textMuted)
                }
            }
            Spacer()
            if weightEntries.count >= 2 {
                let diff = (weightEntries.last?.weight ?? 0) - (weightEntries.first?.weight ?? 0)
                VStack(alignment: .trailing, spacing: 4) {
                    Text("total_change".localized(lang)).font(.caption).foregroundStyle(AppTheme.textMuted)
                    Text("\(diff >= 0 ? "+" : "")\(String(format: "%.1f", diff)) lbs")
                        .font(.headline)
                        .foregroundStyle(diff <= 0 ? AppTheme.neonGreen : AppTheme.hotPink)
                }
            }
        }
    }
    
    // MARK: - Split Picker
    private var splitPicker: some View {
        HStack(spacing: 0) {
            ForEach([SplitType.push, .pull, .legs, .other], id: \.self) { split in
                Button(action: { withAnimation(.easeInOut(duration: 0.25)) { selectedSplit = split } }) {
                    VStack(spacing: 6) {
                        Image(systemName: splitIcon(split))
                            .font(.title3)
                        Text(split.rawValue)
                            .font(.caption.bold())
                    }
                    .foregroundStyle(selectedSplit == split ? .white : AppTheme.textMuted)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        selectedSplit == split
                            ? splitColor(split).opacity(0.3)
                            : Color.clear
                    )
                }
            }
        }
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }
    
    // MARK: - Summary Cards
    private var summaryCards: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "\(selectedSplit.rawValue) \("overview_label".localized(lang))", icon: "chart.bar.fill", color: splitColor(selectedSplit))
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                StatCard(icon: "calendar", value: "\(workouts.count)", label: "sessions_label".localized(lang), color: splitColor(selectedSplit))
                StatCard(icon: "arrow.up.right", value: volumeTrend, label: "volume_trend".localized(lang), color: volumeTrendPositive ? AppTheme.neonGreen : AppTheme.hotPink)
            }
        }
    }
    
    private var volumeTrend: String {
        guard workouts.count >= 2 else { return "—" }
        let latest = totalVolume(for: workouts[0])
        let previous = totalVolume(for: workouts[1])
        if previous == 0 { return "—" }
        let change = Int(((latest - previous) / previous) * 100)
        return change >= 0 ? "+\(change)%" : "\(change)%"
    }
    
    private var volumeTrendPositive: Bool {
        guard workouts.count >= 2 else { return true }
        return totalVolume(for: workouts[0]) >= totalVolume(for: workouts[1])
    }
    
    private func totalVolume(for workout: Workout) -> Double {
        workout.exercises.reduce(0) { $0 + Double($1.sets * $1.reps) * $1.weight }
    }
    
    // MARK: - Session Comparison (Compare based on individual exercise history)
    private var sessionComparison: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "perf_trends".localized(lang), icon: "arrow.left.arrow.right", color: AppTheme.electricBlue)
            
            if workouts.count < 2 {
                Text("keep_working_tip".localized(lang))
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textMuted)
                    .frame(maxWidth: .infinity)
                    .padding(20)
                    .glassCard()
            } else {
                // Header row
                HStack {
                    Text("exercises_title".localized(lang))
                        .font(.caption.bold())
                        .foregroundStyle(AppTheme.textMuted)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text("prev_label".localized(lang))
                        .font(.caption.bold())
                        .foregroundStyle(AppTheme.textSecondary)
                        .frame(width: 80)
                    Text("latest_label".localized(lang))
                        .font(.caption.bold())
                        .foregroundStyle(splitColor(selectedSplit))
                        .frame(width: 80)
                    Text("Δ")
                        .font(.caption.bold())
                        .foregroundStyle(AppTheme.textMuted)
                        .frame(width: 55)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                
                // Compare each exercise based on its own history
                ForEach(exerciseNames, id: \.self) { name in
                    let comparison = getExerciseComparison(for: name)
                    
                    if let latest = comparison.latest {
                        comparisonRow(
                            name: name,
                            prevMaxWeight: comparison.previous?.map(\.weight).max() ?? 0,
                            latestMaxWeight: latest.map(\.weight).max() ?? 0,
                            prevTotalReps: comparison.previous?.reduce(0) { $0 + $1.sets * $1.reps } ?? 0,
                            latestTotalReps: latest.reduce(0) { $0 + $1.sets * $1.reps }
                        )
                    }
                }
            }
        }
    }

    private func getExerciseComparison(for name: String) -> (latest: [Exercise]?, previous: [Exercise]?) {
        var foundLatest: [Exercise]? = nil
        var foundPrevious: [Exercise]? = nil
        
        for workout in workouts {
            let matching = workout.exercises.filter { $0.name == name }
            if !matching.isEmpty {
                if foundLatest == nil {
                    foundLatest = matching
                } else {
                    foundPrevious = matching
                    break
                }
            }
        }
        return (foundLatest, foundPrevious)
    }
    
    private func comparisonRow(name: String, prevMaxWeight: Double, latestMaxWeight: Double, prevTotalReps: Int, latestTotalReps: Int) -> some View {
        VStack(spacing: 6) {
            HStack {
                Text(name)
                    .font(.subheadline.bold())
                    .foregroundStyle(AppTheme.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .lineLimit(1)
                
                Text(prevMaxWeight > 0 ? "\(Int(prevMaxWeight))lbs" : "—")
                    .font(.caption)
                    .foregroundStyle(AppTheme.textSecondary)
                    .frame(width: 80)
                
                Text("\(Int(latestMaxWeight))lbs")
                    .font(.caption.bold())
                    .foregroundStyle(AppTheme.textPrimary)
                    .frame(width: 80)
                
                deltaView(old: prevMaxWeight, new: latestMaxWeight, unit: "lbs")
                    .frame(width: 55)
            }
            
            // Reps row
            HStack {
                Text("total_reps".localized(lang))
                    .font(.caption2)
                    .foregroundStyle(AppTheme.textMuted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                Text(prevTotalReps > 0 ? "\(prevTotalReps)" : "—")
                    .font(.caption2)
                    .foregroundStyle(AppTheme.textMuted)
                    .frame(width: 80)
                
                Text("\(latestTotalReps)")
                    .font(.caption2)
                    .foregroundStyle(AppTheme.textSecondary)
                    .frame(width: 80)
                
                deltaView(old: Double(prevTotalReps), new: Double(latestTotalReps), unit: "")
                    .frame(width: 55)
            }
        }
        .padding(12)
        .glassCard()
    }
    
    private func deltaView(old: Double, new: Double, unit: String) -> some View {
        guard old > 0 else {
            return Text("—")
                .font(.caption2.bold())
                .foregroundStyle(AppTheme.textMuted)
        }
        
        let diff = new - old
        let color: Color = diff > 0 ? AppTheme.neonGreen : (diff < 0 ? AppTheme.hotPink : AppTheme.textMuted)
        let arrow = diff > 0 ? "↑" : (diff < 0 ? "↓" : "—")
        let text = diff == 0 ? "—" : "\(arrow)\(abs(Int(diff)))"
        
        return Text(text)
            .font(.caption2.bold())
            .foregroundStyle(color)
    }
    
    // MARK: - Helpers (use shared SplitType extension)
    private func splitIcon(_ split: SplitType) -> String { split.icon }
    private func splitColor(_ split: SplitType) -> Color { split.color }
}
