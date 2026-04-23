import SwiftUI
import SwiftData

struct WorkoutListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]
    @State private var showAddWorkout = false
    @State private var showDeleteAllAlert = false
    @State private var selectedSplit: String? = nil
    
    private var lang: String {
        profiles.first?.preferredLanguage ?? "en"
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    HStack {
                        Button(action: { showDeleteAllAlert = true }) {
                            Image(systemName: "trash")
                                .foregroundStyle(.red)
                                .font(.title3)
                        }
                        .padding(.trailing, 8)

                        Text("workouts_title".localized(lang))
                            .font(.largeTitle.bold())
                            .foregroundStyle(AppTheme.textPrimary)
                        
                        Spacer()
                    }
                    .padding(.horizontal)
                    .padding(.top, 20)
                    
                    Button(action: { showAddWorkout = true }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("start_workout_label".localized(lang))
                                .fontWeight(.bold)
                        }
                        .font(.headline)
                        .foregroundStyle(AppTheme.electricBlue)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(AppTheme.electricBlue.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                    
                    // Split Filter
                    splitFilter(lang: lang).padding(.horizontal).padding(.top, 8).padding(.bottom, 4)
                    
                    FilteredWorkoutList(selectedSplit: selectedSplit, lang: lang)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showAddWorkout) { WorkoutEditorView() }
            .alert("delete_all_title".localized(lang), isPresented: $showDeleteAllAlert) {
                Button("delete_all_btn".localized(lang), role: .destructive) {
                    deleteAllWorkouts()
                }
                Button("cancel_btn".localized(lang), role: .cancel) {}
            } message: {
                Text("delete_warning".localized(lang))
            }
        }
    }
    
    private func deleteAllWorkouts() {
        do {
            let descriptor = FetchDescriptor<Workout>()
            let allWorkouts = try modelContext.fetch(descriptor)
            for workout in allWorkouts {
                modelContext.delete(workout)
            }
            try modelContext.save()
        } catch {
            #if DEBUG
            print("Failed to delete all workouts: \(error)")
            #endif
        }
    }
    
    // MARK: - Split Filter
    private func splitFilter(lang: String) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                filterChip("all_filter".localized(lang), isSelected: selectedSplit == nil) { selectedSplit = nil }
                filterChip("push_label".localized(lang), isSelected: selectedSplit == "Push", color: AppTheme.electricBlue) { selectedSplit = "Push" }
                filterChip("pull_label".localized(lang), isSelected: selectedSplit == "Pull", color: AppTheme.purple) { selectedSplit = "Pull" }
                filterChip("legs_label".localized(lang), isSelected: selectedSplit == "Legs", color: AppTheme.neonGreen) { selectedSplit = "Legs" }
                filterChip("other_label".localized(lang), isSelected: selectedSplit == "Other", color: AppTheme.hotPink) { selectedSplit = "Other" }
            }
        }
    }
    
    private func filterChip(_ label: String, isSelected: Bool, color: Color = AppTheme.textSecondary, action: @escaping () -> Void) -> some View {
        Button(action: { withAnimation(.easeInOut(duration: 0.2)) { action() } }) {
            Text(label)
                .font(.caption.bold())
                .foregroundStyle(isSelected ? .white : AppTheme.textMuted)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? color.opacity(0.4) : AppTheme.cardBackground)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(isSelected ? color.opacity(0.6) : Color.white.opacity(0.06), lineWidth: 1))
        }
    }
}

struct FilteredWorkoutList: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var workouts: [Workout]
    let lang: String

    init(selectedSplit: String?, lang: String) {
        self.lang = lang
        let sort = [SortDescriptor(\Workout.date, order: .reverse)]
        if let split = selectedSplit {
            if split == "Other" {
                _workouts = Query(filter: #Predicate<Workout> { $0.splitType == "Other" || $0.splitType == nil }, sort: sort)
            } else {
                _workouts = Query(filter: #Predicate<Workout> { $0.splitType == split }, sort: sort)
            }
        } else {
            _workouts = Query(sort: sort)
        }
    }

    var body: some View {
        if workouts.isEmpty {
            Spacer()
            EmptyStateView(icon: "dumbbell", title: "no_workouts_found".localized(lang), subtitle: "try_different_filter".localized(lang))
            Spacer()
        } else {
            List {
                ForEach(workouts) { workout in
                    NavigationLink(destination: WorkoutDetailView(workout: workout)) {
                        workoutRow(workout)
                    }
                    .listRowBackground(AppTheme.cardBackground)
                    .listRowSeparatorTint(Color.white.opacity(0.05))
                }
                .onDelete(perform: deleteWorkouts)
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
    }

    private func workoutRow(_ workout: Workout) -> some View {
        let color = SplitType.color(for: workout.displaySplit)
        let icon = SplitType.icon(for: workout.displaySplit)
        return HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(color.opacity(0.15))
                    .frame(width: 44, height: 44)
                Image(systemName: icon)
                    .foregroundStyle(color)
            }
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text(workout.displaySplit).font(.headline).foregroundStyle(AppTheme.textPrimary)
                    Text("day_label".localized(lang)).font(.caption).foregroundStyle(AppTheme.textMuted)
                }
                HStack(spacing: 12) {
                    Label("\(workout.exercises.count) \("exercises_title".localized(lang))", systemImage: "list.bullet")
                    if workout.duration > 0 { Label("\(workout.duration) min", systemImage: "clock") }
                }
                .font(.caption).foregroundStyle(AppTheme.textSecondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text(workout.date.formatted(.dateTime.month().day().year()))
                    .font(.caption).foregroundStyle(AppTheme.textSecondary)
            }
        }
        .padding(.vertical, 6)
    }

    private func deleteWorkouts(at offsets: IndexSet) {
        let toDelete = offsets.map { workouts[$0] }
        for workout in toDelete { modelContext.delete(workout) }
    }
}
