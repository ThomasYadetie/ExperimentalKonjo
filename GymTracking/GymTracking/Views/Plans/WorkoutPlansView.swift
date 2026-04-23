import SwiftUI
import SwiftData

struct WorkoutPlansView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]
    @Binding var selectedTab: Int
    @State private var selectedPlan: WorkoutPlan? = nil
    @State private var expandedDayId: UUID? = nil
    @State private var showSavedAlert = false
    
    private var lang: String {
        profiles.first?.preferredLanguage ?? "en"
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        if let plan = selectedPlan {
                            planDetailView(plan)
                        } else {
                            splitSelectorView
                        }
                    }
                    .padding()
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .alert("plan_saved_title".localized(lang), isPresented: $showSavedAlert) {
                Button("OK", role: .cancel) { 
                    selectedPlan = nil
                    selectedTab = 1 // Switch to Workouts tab
                }
            } message: {
                Text("plan_saved_msg".localized(lang))
            }
        }
    }
    
    // MARK: - Split Selector
    
    private var splitSelectorView: some View {
        VStack(spacing: 24) {
            // Header
            VStack(alignment: .leading, spacing: 6) {
                Text("plans_header".localized(lang))
                    .font(.largeTitle.bold())
                    .foregroundStyle(AppTheme.textPrimary)
                Text("plans_subtitle".localized(lang))
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 10)
            
            ForEach(WorkoutPlanCatalog.allPlans) { plan in
                splitCard(plan)
            }
        }
    }
    
    private func splitCard(_ plan: WorkoutPlan) -> some View {
        Button {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                selectedPlan = plan
                expandedDayId = nil
            }
        } label: {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(plan.daysPerWeek)-Day Split")
                            .font(.title2.bold())
                            .foregroundStyle(AppTheme.textPrimary)
                        Text(plan.name)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(gradientColor(for: plan.daysPerWeek))
                    }
                    Spacer()
                    ZStack {
                        Circle()
                            .fill(gradientColor(for: plan.daysPerWeek).opacity(0.15))
                            .frame(width: 56, height: 56)
                        Text("\(plan.daysPerWeek)")
                            .font(.title.bold())
                            .foregroundStyle(gradientColor(for: plan.daysPerWeek))
                    }
                }
                
                Text(plan.description)
                    .font(.caption)
                    .foregroundStyle(AppTheme.textMuted)
                    .multilineTextAlignment(.leading)
                
                // Day previews
                HStack(spacing: 6) {
                    ForEach(plan.days) { day in
                        Text(shortLabel(day.title))
                            .font(.caption2.bold())
                            .foregroundStyle(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(themeColor(for: day.color).opacity(0.5))
                            .clipShape(Capsule())
                    }
                }
            }
            .padding(18)
            .glassCard()
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Plan Detail
    
    private func planDetailView(_ plan: WorkoutPlan) -> some View {
        VStack(spacing: 20) {
            // Back + header
            HStack {
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                        selectedPlan = nil
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("back_btn".localized(lang))
                    }
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppTheme.electricBlue)
                }
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text("\(plan.daysPerWeek)-Day Split")
                    .font(.largeTitle.bold())
                    .foregroundStyle(AppTheme.textPrimary)
                Text(plan.name)
                    .font(.headline)
                    .foregroundStyle(gradientColor(for: plan.daysPerWeek))
                Text(plan.description)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
                    .padding(.top, 2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            // Days
            ForEach(plan.days) { day in
                dayCard(day)
            }
            
            // Start Plan button
            GradientButton(
                title: "start_plan_btn".localized(lang),
                icon: "bolt.fill",
                gradient: LinearGradient(
                    colors: [gradientColor(for: plan.daysPerWeek), gradientColor(for: plan.daysPerWeek).opacity(0.6)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            ) {
                savePlanAsWorkouts(plan)
            }
            .padding(.top, 8)
        }
    }
    
    private func dayCard(_ day: PlanDay) -> some View {
        let isExpanded = expandedDayId == day.id
        let color = themeColor(for: day.color)
        
        return VStack(spacing: 0) {
            // Day header (always visible, tappable)
            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                    expandedDayId = isExpanded ? nil : day.id
                }
            } label: {
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(color.opacity(0.15))
                            .frame(width: 44, height: 44)
                        Image(systemName: day.icon)
                            .foregroundStyle(color)
                    }
                    VStack(alignment: .leading, spacing: 3) {
                        Text("\("day_label".localized(lang)) \(day.dayNumber): \(day.title)")
                            .font(.headline)
                            .foregroundStyle(AppTheme.textPrimary)
                        Text(day.focusMuscles)
                            .font(.caption)
                            .foregroundStyle(AppTheme.textSecondary)
                    }
                    Spacer()
                    HStack(spacing: 6) {
                        Text("\(day.exercises.count)")
                            .font(.caption.bold())
                            .foregroundStyle(color)
                        Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                            .font(.caption2.bold())
                            .foregroundStyle(AppTheme.textMuted)
                    }
                }
                .padding(14)
            }
            .buttonStyle(.plain)
            
            // Expanded exercise list
            if isExpanded {
                VStack(spacing: 0) {
                    Divider()
                        .background(Color.white.opacity(0.06))
                    
                    ForEach(Array(day.exercises.enumerated()), id: \.element.id) { index, exercise in
                        exerciseRow(exercise, index: index + 1, color: color)
                        if index < day.exercises.count - 1 {
                            Divider()
                                .background(Color.white.opacity(0.04))
                                .padding(.leading, 44)
                        }
                    }
                }
                .padding(.bottom, 6)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .glassCard()
    }
    
    private func exerciseRow(_ exercise: PlannedExercise, index: Int, color: Color) -> some View {
        HStack(spacing: 12) {
            Text("\(index)")
                .font(.caption2.bold())
                .foregroundStyle(color)
                .frame(width: 22, height: 22)
                .background(color.opacity(0.12))
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 2) {
                Text(exercise.name)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppTheme.textPrimary)
                HStack(spacing: 12) {
                    Label("\(exercise.sets) \("sets_label".localized(lang))", systemImage: "square.stack.fill")
                    Label("\(exercise.reps) \("reps_label".localized(lang))", systemImage: "repeat")
                    Label("\(exercise.restSeconds)s rest", systemImage: "timer")
                }
                .font(.caption2)
                .foregroundStyle(AppTheme.textMuted)
            }
            Spacer()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }
    
    // MARK: - Save Plan
    
    private func savePlanAsWorkouts(_ plan: WorkoutPlan) {
        let calendar = Calendar.current
        let today = Date()
        
        for day in plan.days {
            let workoutDate = calendar.date(byAdding: .day, value: day.dayNumber - 1, to: today) ?? today
            
            // Detect split type from exercise names
            let exerciseNames = day.exercises.map { $0.name }
            let detectedSplit = SplitType.detect(from: exerciseNames)
            
            let workout = Workout(
                date: workoutDate,
                type: WorkoutType.strength.rawValue,
                splitType: detectedSplit.rawValue,
                duration: 0,
                notes: "📋 \(plan.name) — \(day.title)"
            )
            modelContext.insert(workout)
            
            for planned in day.exercises {
                // Parse first number from reps string (e.g. "8-10" → 8)
                let repCount = Int(planned.reps.components(separatedBy: CharacterSet.decimalDigits.inverted).first ?? "0") ?? 0
                let exercise = Exercise(
                    date: workoutDate,
                    name: planned.name,
                    sets: planned.sets,
                    reps: repCount,
                    weight: 0,
                    difficulty: "5",
                    workout: workout
                )
                modelContext.insert(exercise)
                
                // Create individual ExerciseSet objects — one per set — to follow
                // the per-set data standard used by WorkoutEditorView and CSV export/import.
                for _ in 0..<planned.sets {
                    let set = ExerciseSet(reps: repCount, weight: 0, difficulty: "5", exercise: exercise)
                    modelContext.insert(set)
                    exercise.exerciseSets.append(set)
                }
                
                workout.exercises.append(exercise)
            }
        }
        
        try? modelContext.save()
        showSavedAlert = true
    }
    
    // MARK: - Helpers
    
    private func gradientColor(for days: Int) -> Color {
        switch days {
        case 3: return AppTheme.neonGreen
        case 4: return AppTheme.electricBlue
        case 5: return AppTheme.purple
        default: return AppTheme.amber
        }
    }
    
    private func themeColor(for key: String) -> Color {
        switch key {
        case "blue": return AppTheme.electricBlue
        case "purple": return AppTheme.purple
        case "green": return AppTheme.neonGreen
        case "amber": return AppTheme.amber
        case "pink": return AppTheme.hotPink
        default: return AppTheme.textSecondary
        }
    }
    
    private func shortLabel(_ title: String) -> String {
        let words = title.split(separator: " ")
        if words.count == 1 { return String(words[0].prefix(4)) }
        return words.map { String($0.prefix(1)) }.joined()
    }
}
