import SwiftUI
import SwiftData

struct WorkoutListView: View {
    @State private var showAddWorkout = false
    @State private var selectedSplit: String? = nil
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    HStack {
                        Text("Workouts")
                            .font(.largeTitle.bold())
                            .foregroundStyle(AppTheme.textPrimary)
                        Spacer()
                        Button(action: { showAddWorkout = true }) {
                            Image(systemName: "plus.circle.fill")
                                .foregroundStyle(AppTheme.electricBlue).font(.title)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 20)
                    .padding(.bottom, 10)
                    
                    // Split Filter
                    splitFilter.padding(.horizontal).padding(.top, 8).padding(.bottom, 4)
                    
                    FilteredWorkoutList(selectedSplit: selectedSplit)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showAddWorkout) { WorkoutEditorView() }
        }
    }
    
    // MARK: - Split Filter
    private var splitFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                filterChip("All", isSelected: selectedSplit == nil) { selectedSplit = nil }
                filterChip("Push", isSelected: selectedSplit == "Push", color: AppTheme.electricBlue) { selectedSplit = "Push" }
                filterChip("Pull", isSelected: selectedSplit == "Pull", color: AppTheme.purple) { selectedSplit = "Pull" }
                filterChip("Legs", isSelected: selectedSplit == "Legs", color: AppTheme.neonGreen) { selectedSplit = "Legs" }
                filterChip("Other", isSelected: selectedSplit == "Other", color: AppTheme.hotPink) { selectedSplit = "Other" }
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

    init(selectedSplit: String?) {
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
            EmptyStateView(icon: "dumbbell", title: "No Workouts Found", subtitle: "Try a different filter or add a workout.")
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
                    Text("Day").font(.caption).foregroundStyle(AppTheme.textMuted)
                }
                HStack(spacing: 12) {
                    Label("\(workout.exercises.count) exercises", systemImage: "list.bullet")
                    if workout.duration > 0 { Label("\(workout.duration) min", systemImage: "clock") }
                }
                .font(.caption).foregroundStyle(AppTheme.textSecondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text(workout.date.formatted(.dateTime.month(.abbreviated).day()))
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
