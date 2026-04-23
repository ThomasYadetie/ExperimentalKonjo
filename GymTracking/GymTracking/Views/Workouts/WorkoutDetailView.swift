import SwiftUI
import SwiftData

struct WorkoutDetailView: View {
    @Query private var profiles: [UserProfile]
    let workout: Workout
    @State private var showEdit = false
    @State private var previewExerciseName: String?
    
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
        .sheet(item: Binding(
            get: { previewExerciseName.map { PreviewItem(name: $0) } },
            set: { previewExerciseName = $0?.name }
        )) { item in
            ExercisePreviewSheet(name: item.name)
        }
    }
    
    struct PreviewItem: Identifiable {
        let id = UUID()
        let name: String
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
                let exerciseCount = workout.exercises.count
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
                VStack(spacing: 12) {
                    HStack(spacing: 12) {
                        ExerciseMediaView(name: exercise.name, size: 44, contentMode: .fit)
                        
                        Text(exercise.name)
                            .font(.headline)
                            .foregroundStyle(AppTheme.textPrimary)
                        
                        Spacer()
                        
                        if !exercise.name.isEmpty {
                            Button(action: { previewExerciseName = exercise.name }) {
                                Image(systemName: "info.circle")
                                    .foregroundStyle(AppTheme.electricBlue)
                            }
                        }
                    }
                    
                    Divider().background(Color.white.opacity(0.05))
                    
                    VStack(spacing: 6) {
                        if exercise.exerciseSets.isEmpty {
                            // Fallback for old data
                            setDetailRow(index: 1, reps: exercise.reps, weight: exercise.weight, difficulty: exercise.difficulty, lang: lang)
                        } else {
                            ForEach(Array(exercise.exerciseSets.enumerated()), id: \.offset) { index, set in
                                setDetailRow(index: index + 1, reps: set.reps, weight: set.weight, difficulty: set.difficulty, lang: lang)
                            }
                        }
                    }
                }
                .padding(14).glassCard()
            }
        }
    }
    
    private func setDetailRow(index: Int, reps: Int, weight: Double, difficulty: String, lang: String) -> some View {
        HStack(spacing: 10) {
            Text("\(index)")
                .font(.caption.bold())
                .foregroundStyle(AppTheme.textMuted)
                .frame(width: 20, alignment: .leading)
            
            HStack(spacing: 4) {
                Text("\(reps)").font(.subheadline.bold()).foregroundStyle(AppTheme.textPrimary)
                Text("reps_label".localized(lang)).font(.caption2).foregroundStyle(AppTheme.textMuted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: 4) {
                Text("\(Int(weight))").font(.subheadline.bold()).foregroundStyle(AppTheme.textPrimary)
                Text("lbs").font(.caption2).foregroundStyle(AppTheme.textMuted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            DifficultyBadge(difficulty: difficulty)
        }
        .padding(.vertical, 2)
    }
    
    private func exerciseStat(_ label: String, value: String) -> some View {
        VStack(spacing: 2) {
            Text(value).font(.subheadline.bold()).foregroundStyle(AppTheme.textPrimary)
            Text(label).font(.caption2).foregroundStyle(AppTheme.textMuted)
        }
        .frame(maxWidth: .infinity)
    }
}
