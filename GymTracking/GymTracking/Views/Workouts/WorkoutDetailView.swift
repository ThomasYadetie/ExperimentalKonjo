import SwiftUI

struct WorkoutDetailView: View {
    let workout: Workout
    @State private var showEdit = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                headerCard
                exercisesList
            }
            .padding()
        }
        .background(AppTheme.background)
        .navigationTitle("Workout Detail")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Edit") { showEdit = true }
                    .foregroundStyle(AppTheme.electricBlue)
            }
        }
        .sheet(isPresented: $showEdit) {
            WorkoutEditorView(workout: workout)
        }
    }
    
    private var headerCard: some View {
        VStack(spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        Text(workout.type).font(.title2.bold()).foregroundStyle(AppTheme.textPrimary)
                        Text("•").foregroundStyle(AppTheme.textMuted)
                        Text(workout.displaySplit).font(.headline).foregroundStyle(AppTheme.electricBlue)
                    }
                    Text(workout.date.formatted(.dateTime.weekday(.wide).month(.wide).day()))
                        .font(.subheadline).foregroundStyle(AppTheme.textSecondary)
                }
                Spacer()
            }
            HStack(spacing: 20) {
                detailStat(icon: "clock", value: "\(workout.duration)", unit: "min")
                detailStat(icon: "list.bullet", value: "\(workout.exercises.count)", unit: "exercises")
            }
            if !workout.notes.isEmpty {
                Text(workout.notes).font(.subheadline).foregroundStyle(AppTheme.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(18).glassCard()
    }
    
    private func detailStat(icon: String, value: String, unit: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon).foregroundStyle(AppTheme.electricBlue)
            Text(value).font(.title3.bold()).foregroundStyle(AppTheme.textPrimary)
            Text(unit).font(.caption2).foregroundStyle(AppTheme.textMuted)
        }
        .frame(maxWidth: .infinity)
    }
    
    private var exercisesList: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "Exercises", icon: "list.bullet", color: AppTheme.neonGreen)
            ForEach(workout.exercises) { exercise in
                VStack(spacing: 10) {
                    HStack {
                        Text(exercise.name).font(.headline).foregroundStyle(AppTheme.textPrimary)
                        
                        if let url = exercise.infoURL {
                            Link(destination: url) {
                                Image(systemName: "info.circle")
                                    .foregroundStyle(AppTheme.electricBlue)
                                    .font(.subheadline)
                            }
                        }
                        
                        Spacer()
                        DifficultyBadge(difficulty: exercise.difficulty)
                    }
                    HStack(spacing: 16) {
                        exerciseStat("Sets", value: "\(exercise.sets)")
                        exerciseStat("Reps", value: "\(exercise.reps)")
                        exerciseStat("Weight", value: "\(Int(exercise.weight)) lbs")
                    }
                }
                .padding(14).glassCard()
            }
        }
    }
    
    private func exerciseStat(_ label: String, value: String) -> some View {
        VStack(spacing: 2) {
            Text(value).font(.subheadline.bold()).foregroundStyle(AppTheme.textPrimary)
            Text(label).font(.caption2).foregroundStyle(AppTheme.textMuted)
        }
        .frame(maxWidth: .infinity)
    }
}
