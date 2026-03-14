import SwiftUI
import SwiftData

struct WorkoutDetailView: View {
    @Query private var profiles: [UserProfile]
    let workout: Workout
    @State private var showEdit = false
    
    private var lang: String {
        profiles.first?.preferredLanguage ?? "en"
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                headerCard(lang: lang)
                exercisesList(lang: lang)
            }
            .padding()
        }
        .background(AppTheme.background)
        .navigationTitle("workouts_title".localized(lang))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("edit_workout_btn".localized(lang)) { showEdit = true }
                    .foregroundStyle(AppTheme.electricBlue)
            }
        }
        .sheet(isPresented: $showEdit) {
            WorkoutEditorView(workout: workout)
        }
    }
    
    private func headerCard(lang: String) -> some View {
        VStack(spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        Text(workout.type).font(.title2.bold()).foregroundStyle(AppTheme.textPrimary)
                        Text("•").foregroundStyle(AppTheme.textMuted)
                        Text(workout.displaySplit).font(.headline).foregroundStyle(AppTheme.electricBlue)
                    }
                    Text(workout.date.formatted(.dateTime.weekday(.wide).month(.wide).day().year()))
                        .font(.subheadline).foregroundStyle(AppTheme.textSecondary)
                }
                Spacer()
            }
            HStack(spacing: 20) {
                detailStat(icon: "clock", value: "\(workout.duration)", unit: "duration_placeholder".localized(lang))
                let exerciseCount = (try? workout.exercises.count) ?? 0
                detailStat(icon: "list.bullet", value: "\(exerciseCount)", unit: "exercises_title".localized(lang))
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
    
    private func exercisesList(lang: String) -> some View {
        VStack(spacing: 12) {
            SectionHeader(title: "exercises_title".localized(lang), icon: "list.bullet", color: AppTheme.neonGreen)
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
                        exerciseStat("sets_label".localized(lang), value: "\(exercise.sets)")
                        exerciseStat("reps_label".localized(lang), value: "\(exercise.reps)")
                        exerciseStat("weight_label".localized(lang), value: "\(Int(exercise.weight)) lbs")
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
