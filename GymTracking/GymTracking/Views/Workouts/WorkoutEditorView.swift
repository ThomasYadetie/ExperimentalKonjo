import SwiftUI
import SwiftData

struct WorkoutEditorView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var profiles: [UserProfile]
    
    @Query(sort: \Exercise.date, order: .reverse) private var exerciseHistory: [Exercise]
    
    let workout: Workout?
    
    @State private var date: Date
    @State private var type: WorkoutType
    @State private var splitType: SplitType
    @State private var duration: String
    @State private var notes: String
    @State private var exercises: [ExerciseInput]
    @FocusState private var focusedExerciseId: UUID?
    
    private var allExercises: [String] { ExerciseLibrary.allExercises }

    
    private var frequentExercises: [String] {
        let counts = exerciseHistory.reduce(into: [:]) { counts, ex in
            counts[ex.name, default: 0] += 1
        }
        return counts.sorted { $0.value > $1.value }.map { $0.key }
    }
    
    func filteredExercises(for text: String) -> [String] {
        let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedText.isEmpty {
            // Suggest frequent ones if empty
            return Array(frequentExercises.prefix(10))
        }
        
        let matchingHistory = frequentExercises.filter { $0.localizedCaseInsensitiveContains(trimmedText) }
        let matchingStatic = allExercises.filter { $0.localizedCaseInsensitiveContains(trimmedText) }
        
        // Combine, prioritize history, and remove duplicates
        let combined = matchingHistory + matchingStatic
        var seen = Set<String>()
        return combined.filter { seen.insert($0).inserted }
    }
    
    private func autoFillExercise(_ exercise: Binding<ExerciseInput>, with name: String) {
        exercise.wrappedValue.name = name
        // Find most recent instance of this exercise to auto-fill data
        if let lastInstance = exerciseHistory.first(where: { $0.name.lowercased() == name.lowercased() }) {
            exercise.wrappedValue.sets = "\(lastInstance.sets)"
            exercise.wrappedValue.reps = "\(lastInstance.reps)"
            exercise.wrappedValue.weight = lastInstance.weight > 0 ? String(format: "%.1f", lastInstance.weight).replacingOccurrences(of: ".0", with: "") : ""
            // Not filling difficulty as it might vary, but keeping it as is or default
        }
    }
    init(workout: Workout? = nil) {
        self.workout = workout
        _date = State(initialValue: workout?.date ?? .now)
        _type = State(initialValue: WorkoutType(rawValue: workout?.type ?? "") ?? .strength)
        _splitType = State(initialValue: SplitType(rawValue: workout?.displaySplit ?? "") ?? .push)
        _duration = State(initialValue: workout.map { "\($0.duration)" } ?? "")
        _notes = State(initialValue: workout?.notes ?? "")
        
        let initialExercises = workout?.exercises.map {
            ExerciseInput(name: $0.name, sets: "\($0.sets)", reps: "\($0.reps)", weight: "\($0.weight)", difficulty: $0.difficulty)
        } ?? [ExerciseInput()]
        _exercises = State(initialValue: initialExercises)
    }
    
    struct ExerciseInput: Identifiable {
        let id = UUID()
        var name = ""
        var sets = ""
        var reps = ""
        var weight = ""
        var difficulty = "5"
    }
    var body: some View {
        let lang = profiles.first?.preferredLanguage ?? "en"
        return NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        workoutInfoSection(lang: lang)
                        exercisesSection(lang: lang)
                    }
                    .padding()
                }
            }
            .navigationTitle(workout == nil ? "add_workout_btn".localized(lang) : "edit_workout_btn".localized(lang))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("cancel_btn".localized(lang)) { dismiss() }.foregroundStyle(AppTheme.textSecondary)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { saveWorkout() }) {
                        Text(workout == nil ? "save_btn".localized(lang) : "update_workout_btn".localized(lang))
                            .fontWeight(.semibold)
                            .foregroundStyle(AppTheme.electricBlue)
                    }
                }
            }
        }
    }
    
    private func workoutInfoSection(lang: String) -> some View {
        VStack(spacing: 14) {
            SectionHeader(title: "workout_info_header".localized(lang), icon: "info.circle.fill", color: AppTheme.electricBlue)
            VStack(spacing: 12) {
                DatePicker("date_picker_label".localized(lang), selection: $date, displayedComponents: .date)
                    .tint(AppTheme.electricBlue).foregroundStyle(AppTheme.textPrimary)
                HStack {
                    Text("type_picker_label".localized(lang)).foregroundStyle(AppTheme.textPrimary)
                    Spacer()
                    Picker("type_picker_label".localized(lang), selection: $type) {
                        ForEach(WorkoutType.allCases, id: \.self) { t in Text(t.rawValue).tag(t) }
                    }.tint(AppTheme.electricBlue)
                }
                HStack {
                    Text("split_picker_label".localized(lang)).foregroundStyle(AppTheme.textPrimary)
                    Spacer()
                    Picker("split_picker_label".localized(lang), selection: $splitType) {
                        ForEach([SplitType.push, .pull, .legs, .other], id: \.self) { s in Text(s.rawValue).tag(s) }
                    }.tint(AppTheme.neonGreen)
                }
                HStack(spacing: 12) {
                    inputField("duration_placeholder".localized(lang), text: $duration, icon: "clock")
                }
                TextField("notes_placeholder".localized(lang), text: $notes, axis: .vertical)
                    .textFieldStyle(.plain).foregroundStyle(AppTheme.textPrimary)
                    .padding(12).background(AppTheme.cardBackgroundLight)
                    .clipShape(RoundedRectangle(cornerRadius: 10)).lineLimit(2...4)
            }
            .padding(16).glassCard()
        }
    }
    
    private func exercisesSection(lang: String) -> some View {
        VStack(spacing: 14) {
            HStack {
                SectionHeader(title: "exercises_title".localized(lang), icon: "list.bullet", color: AppTheme.neonGreen)
                Spacer()
                Button(action: { exercises.insert(ExerciseInput(), at: 0) }) {
                    Image(systemName: "plus.circle.fill").foregroundStyle(AppTheme.neonGreen).font(.title3)
                }
            }
            ForEach($exercises) { $exercise in
                exerciseRow(exercise: $exercise, lang: lang)
            }
        }
    }
    
    private func exerciseRow(exercise: Binding<ExerciseInput>, lang: String) -> some View {
        VStack(spacing: 10) {
            HStack {
                TextField("name_placeholder".localized(lang), text: exercise.name)
                    .focused($focusedExerciseId, equals: exercise.wrappedValue.id)
                    .textFieldStyle(.plain)
                    .foregroundStyle(AppTheme.textPrimary)
                    .font(.headline)
                
                if let url = exerciseInfoURL(for: exercise.wrappedValue.name) {
                    Link(destination: url) {
                        Image(systemName: "info.circle")
                            .foregroundStyle(AppTheme.electricBlue)
                    }
                }
                
                let currentText = exercise.wrappedValue.name
                if focusedExerciseId == exercise.wrappedValue.id &&
                    !currentText.isEmpty &&
                    !allExercises.contains(currentText) {
                    let matching = filteredExercises(for: currentText)
                    if !matching.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                ForEach(matching.prefix(5), id: \.self) { suggestion in
                                    Button(action: {
                                        autoFillExercise(exercise, with: suggestion)
                                        focusedExerciseId = nil
                                    }) {
                                        Text(suggestion)
                                            .font(.caption)
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 6)
                                            .background(AppTheme.electricBlue.opacity(0.15))
                                            .foregroundStyle(AppTheme.electricBlue)
                                            .clipShape(Capsule())
                                    }
                                }
                            }
                        }
                    }
                }
                
                Menu {
                    ForEach(filteredExercises(for: exercise.wrappedValue.name).prefix(20), id: \.self) { suggestion in
                        Button(suggestion) {
                            autoFillExercise(exercise, with: suggestion)
                            focusedExerciseId = nil
                        }
                    }
                } label: {
                    Image(systemName: "chevron.down.circle.fill")
                        .foregroundStyle(AppTheme.electricBlue)
                        .font(.title3)
                }
                
                if exercises.count > 1 {
                    Button(action: { exercises.removeAll(where: { $0.id == exercise.wrappedValue.id }) }) {
                        Image(systemName: "trash")
                            .foregroundStyle(AppTheme.hotPink)
                            .font(.caption)
                    }
                }
            }
            HStack(spacing: 8) {
                miniInput("sets_label".localized(lang), text: exercise.sets)
                miniInput("reps_label".localized(lang), text: exercise.reps)
                miniInput("weight_label".localized(lang), text: exercise.weight)
            }
            HStack {
                Text("difficulty_label".localized(lang)).font(.caption).foregroundStyle(AppTheme.textSecondary)
                Spacer()
                miniInput("1-10", text: exercise.difficulty)
                    .frame(width: 60)
            }
        }
        .padding(14)
        .glassCard()
    }
    
    private func exerciseInfoURL(for name: String) -> URL? {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        
        let formattedName = trimmed.lowercased()
            .replacingOccurrences(of: " ", with: "-")
            .replacingOccurrences(of: "(", with: "")
            .replacingOccurrences(of: ")", with: "")
        return URL(string: "https://liftmanual.com/\(formattedName)/")
    }
    
    private func inputField(_ placeholder: String, text: Binding<String>, icon: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon).foregroundStyle(AppTheme.textMuted).font(.caption)
            TextField(placeholder, text: text).keyboardType(.numberPad)
                .foregroundStyle(AppTheme.textPrimary).font(.subheadline)
        }
        .padding(10).background(AppTheme.cardBackgroundLight)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
    
    private func miniInput(_ placeholder: String, text: Binding<String>) -> some View {
        VStack(spacing: 4) {
            Text(placeholder).font(.caption2).foregroundStyle(AppTheme.textMuted)
            TextField("0", text: text).keyboardType(.decimalPad).multilineTextAlignment(.center)
                .foregroundStyle(AppTheme.textPrimary).font(.subheadline.bold())
                .padding(8).background(AppTheme.cardBackgroundLight)
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }
    
    private func saveWorkout() {
        let exerciseNames = exercises.filter { !$0.name.isEmpty }.map { $0.name }
        let detectedSplit = SplitType.detect(from: exerciseNames)
        
        // If the user explicitly chose "Other", keep it. Otherwise, auto-detect it if possible, else fallback to selected
        let finalSplit: String
        if splitType == .other {
            finalSplit = SplitType.other.rawValue
        } else {
            finalSplit = detectedSplit != .other ? detectedSplit.rawValue : splitType.rawValue
        }
        let validInputs = exercises.filter { !$0.name.isEmpty }
        
        let currentWorkout: Workout
        if let existing = workout {
            currentWorkout = existing
            currentWorkout.date = date
            currentWorkout.type = type.rawValue
            currentWorkout.splitType = finalSplit
            currentWorkout.duration = Int(duration) ?? 0
            currentWorkout.notes = notes
            
            // Update exercises in place where possible; add/remove only as needed
            for (index, input) in validInputs.enumerated() {
                if index < currentWorkout.exercises.count {
                    let ex = currentWorkout.exercises[index]
                    ex.date = date
                    ex.name = input.name
                    ex.sets = Int(input.sets) ?? 0
                    ex.reps = Int(input.reps) ?? 0
                    ex.weight = Double(input.weight) ?? 0
                    ex.difficulty = normalizedDifficulty(input.difficulty)
                } else {
                    let ex = Exercise(date: date, name: input.name, sets: Int(input.sets) ?? 0, reps: Int(input.reps) ?? 0, weight: Double(input.weight) ?? 0, difficulty: normalizedDifficulty(input.difficulty), workout: currentWorkout)
                    currentWorkout.exercises.append(ex)
                }
            }
            while currentWorkout.exercises.count > validInputs.count {
                let ex = currentWorkout.exercises.removeLast()
                modelContext.delete(ex)
            }
        } else {
            currentWorkout = Workout(date: date, type: type.rawValue, splitType: finalSplit, duration: Int(duration) ?? 0, notes: notes)
            modelContext.insert(currentWorkout)
            for input in validInputs {
                let ex = Exercise(date: date, name: input.name, sets: Int(input.sets) ?? 0, reps: Int(input.reps) ?? 0, weight: Double(input.weight) ?? 0, difficulty: normalizedDifficulty(input.difficulty), workout: currentWorkout)
                currentWorkout.exercises.append(ex)
            }
        }
        
        try? modelContext.save()
        dismiss()
    }
    
    private func normalizedDifficulty(_ text: String) -> String {
        let value = Int(text) ?? 5
        let clamped = min(max(value, 1), 10)
        return "\(clamped)"
    }
}
