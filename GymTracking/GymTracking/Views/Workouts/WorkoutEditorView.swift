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
    @State private var previewExerciseName: String?
    @State private var showExercisePicker = false
    
    private var allExercises: [String] { ExerciseLibrary.allExercises }

    
    private var frequentExercises: [String] {
        let counts = exerciseHistory.reduce(into: [:]) { counts, ex in
            counts[ex.name, default: 0] += 1
        }
        return counts.sorted { $0.value > $1.value }.map { $0.key }
    }
    
    private func autoFillExercise(_ exercise: Binding<ExerciseInput>, with name: String) {
        exercise.wrappedValue.name = name
        // Find most recent instance of this exercise to auto-fill data
        if let lastInstance = exerciseHistory.first(where: { $0.name.lowercased() == name.lowercased() }) {
            let lastSets = lastInstance.exerciseSets.map { s in
                SetInput(reps: "\(s.reps)", weight: "\(s.weight)", difficulty: s.difficulty)
            }
            if !lastSets.isEmpty {
                exercise.wrappedValue.sets = lastSets
            } else {
                exercise.wrappedValue.sets = [SetInput(reps: "\(lastInstance.reps)", weight: "\(lastInstance.weight)", difficulty: lastInstance.difficulty)]
            }
        } else {
            exercise.wrappedValue.sets = [SetInput()]
        }
    }
    init(workout: Workout? = nil) {
        self.workout = workout
        _date = State(initialValue: workout?.date ?? .now)
        _type = State(initialValue: WorkoutType(rawValue: workout?.type ?? "") ?? .strength)
        _splitType = State(initialValue: SplitType(rawValue: workout?.displaySplit ?? "") ?? .push)
        _duration = State(initialValue: workout.map { "\($0.duration)" } ?? "")
        _notes = State(initialValue: workout?.notes ?? "")
        
        let initialExercises: [ExerciseInput] = workout?.exercises.map { ex -> ExerciseInput in
            let setInputs = ex.exerciseSets.map { s in
                SetInput(reps: "\(s.reps)", weight: "\(s.weight)", difficulty: s.difficulty)
            }
            // Fallback for exercises without explicit sets
            let finalSets = setInputs.isEmpty ? [SetInput(reps: "\(ex.reps)", weight: "\(ex.weight)", difficulty: ex.difficulty)] : setInputs
            return ExerciseInput(name: ex.name, sets: finalSets)
        } ?? []
        _exercises = State(initialValue: initialExercises)
    }
    
    struct ExerciseInput: Identifiable {
        let id = UUID()
        var name = ""
        var sets: [SetInput] = []
    }
    
    struct SetInput: Identifiable {
        let id = UUID()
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
            .sheet(item: Binding(
                get: { previewExerciseName.map { PreviewItem(name: $0) } },
                set: { previewExerciseName = $0?.name }
            )) { item in
                ExercisePreviewSheet(name: item.name)
            }
            .sheet(isPresented: $showExercisePicker) {
                ExercisePickerView { selectedName in
                    var newInput = ExerciseInput()
                    autoFillExercise(Binding(get: { newInput }, set: { newInput = $0 }), with: selectedName)
                    exercises.append(newInput)
                }
            }
        }
    }
    
    struct PreviewItem: Identifiable {
        let id = UUID()
        let name: String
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
        VStack(spacing: 16) {
            HStack {
                SectionHeader(title: "exercises_title".localized(lang), icon: "list.bullet", color: AppTheme.neonGreen)
                Spacer()
            }
            
            if !exercises.isEmpty {
                Button(action: { showExercisePicker = true }) {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                        Text("Add Exercise")
                    }
                    .font(.subheadline.bold())
                    .foregroundStyle(AppTheme.neonGreen)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(AppTheme.neonGreen.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            
            if exercises.isEmpty {
                Button(action: { showExercisePicker = true }) {
                    VStack(spacing: 12) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 40))
                            .foregroundStyle(AppTheme.neonGreen)
                        Text("Add Exercise")
                            .font(.headline)
                            .foregroundStyle(AppTheme.textPrimary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                    .glassCard()
                }
            } else {
                ForEach($exercises) { $exercise in
                    exerciseRow(exercise: $exercise, lang: lang)
                }
            }
        }
    }
    
    private func exerciseRow(exercise: Binding<ExerciseInput>, lang: String) -> some View {
        VStack(spacing: 12) {
            HStack {
                ExerciseMediaView(name: exercise.wrappedValue.name, size: 48, contentMode: .fit)
                
                VStack(alignment: .leading, spacing: 2) {
                    TextField("", text: exercise.name)
                        .font(.headline)
                        .foregroundStyle(AppTheme.textPrimary)
                        .textFieldStyle(.plain)
                    
                    HStack(spacing: 12) {
                        Button(action: { previewExerciseName = exercise.wrappedValue.name }) {
                            Label("Preview", systemImage: "info.circle")
                                .font(.caption2)
                                .foregroundStyle(AppTheme.electricBlue)
                        }
                        
                        Button(action: { exercises.removeAll(where: { $0.id == exercise.wrappedValue.id }) }) {
                            Label("Remove", systemImage: "trash")
                                .font(.caption2)
                                .foregroundStyle(AppTheme.hotPink)
                        }
                    }
                }
                Spacer()
            }
            
            Divider().background(Color.white.opacity(0.05))
            
            VStack(spacing: 10) {
                ForEach(0..<exercise.wrappedValue.sets.count, id: \.self) { index in
                    SetRow(
                        index: index + 1,
                        reps: exercise.sets[index].reps,
                        weight: exercise.sets[index].weight,
                        difficulty: exercise.sets[index].difficulty,
                        onRemove: exercise.wrappedValue.sets.count > 1 ? {
                            exercise.wrappedValue.sets.remove(at: index)
                        } : nil
                    )
                }
                
                Button(action: {
                    let lastSet = exercise.wrappedValue.sets.last ?? SetInput()
                    exercise.wrappedValue.sets.append(SetInput(reps: lastSet.reps, weight: lastSet.weight, difficulty: lastSet.difficulty))
                }) {
                    Label("Add Set", systemImage: "plus.circle.fill")
                        .font(.caption.bold())
                        .foregroundStyle(AppTheme.neonGreen)
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity)
                        .background(AppTheme.neonGreen.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                .padding(.top, 4)
            }
        }
        .padding(16)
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
            
            // Update exercises in place where possible
            for (index, input) in validInputs.enumerated() {
                let ex: Exercise
                if index < currentWorkout.exercises.count {
                    ex = currentWorkout.exercises[index]
                    ex.date = date
                    ex.name = input.name
                } else {
                    ex = Exercise(date: date, name: input.name, workout: currentWorkout)
                    currentWorkout.exercises.append(ex)
                }
                
                updateExerciseSets(for: ex, with: input.sets)
            }
            while currentWorkout.exercises.count > validInputs.count {
                let ex = currentWorkout.exercises.removeLast()
                modelContext.delete(ex)
            }
        } else {
            currentWorkout = Workout(date: date, type: type.rawValue, splitType: finalSplit, duration: Int(duration) ?? 0, notes: notes)
            modelContext.insert(currentWorkout)
            for input in validInputs {
                let ex = Exercise(date: date, name: input.name, workout: currentWorkout)
                currentWorkout.exercises.append(ex)
                updateExerciseSets(for: ex, with: input.sets)
            }
        }
        
        try? modelContext.save()
        dismiss()
    }
    
    private func updateExerciseSets(for exercise: Exercise, with inputs: [SetInput]) {
        // Update summary fields for backward compat
        exercise.sets = inputs.count
        if let first = inputs.first {
            exercise.reps = Int(first.reps) ?? 0
            exercise.weight = Double(first.weight) ?? 0
            exercise.difficulty = normalizedDifficulty(first.difficulty)
        }
        
        // Update individual sets
        for (index, input) in inputs.enumerated() {
            if index < exercise.exerciseSets.count {
                let s = exercise.exerciseSets[index]
                s.reps = Int(input.reps) ?? 0
                s.weight = Double(input.weight) ?? 0
                s.difficulty = normalizedDifficulty(input.difficulty)
            } else {
                let s = ExerciseSet(reps: Int(input.reps) ?? 0, weight: Double(input.weight) ?? 0, difficulty: normalizedDifficulty(input.difficulty), exercise: exercise)
                exercise.exerciseSets.append(s)
            }
        }
        
        while exercise.exerciseSets.count > inputs.count {
            let s = exercise.exerciseSets.removeLast()
            modelContext.delete(s)
        }
    }
    
    private func normalizedDifficulty(_ text: String) -> String {
        let value = Int(text) ?? 5
        let clamped = min(max(value, 1), 10)
        return "\(clamped)"
    }
}

struct ExercisePickerView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    let onSelect: (String) -> Void
    
    private var allExercises: [String] { ExerciseLibrary.allExercises }
    
    private var filteredExercises: [String] {
        if searchText.isEmpty {
            return allExercises
        }
        return allExercises.filter { $0.localizedCaseInsensitiveContains(searchText) }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundStyle(AppTheme.textMuted)
                        TextField("Search exercises...", text: $searchText)
                            .textFieldStyle(.plain)
                            .foregroundStyle(AppTheme.textPrimary)
                    }
                    .padding()
                    .background(AppTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 15))
                    .padding()
                    
                    List {
                        if !searchText.isEmpty && !allExercises.contains(where: { $0.lowercased() == searchText.lowercased() }) {
                            Button(action: {
                                onSelect(searchText)
                                dismiss()
                            }) {
                                HStack(spacing: 16) {
                                    ZStack {
                                        Circle().fill(AppTheme.electricBlue.opacity(0.1)).frame(width: 50, height: 50)
                                        Image(systemName: "plus").foregroundStyle(AppTheme.electricBlue)
                                    }
                                    VStack(alignment: .leading) {
                                        Text("Add Custom Exercise").font(.caption).foregroundStyle(AppTheme.textSecondary)
                                        Text(searchText).font(.headline).foregroundStyle(AppTheme.textPrimary)
                                    }
                                    Spacer()
                                }
                            }
                            .listRowBackground(AppTheme.cardBackground)
                            .listRowSeparatorTint(Color.white.opacity(0.1))
                        }
                        
                        ForEach(filteredExercises, id: \.self) { exercise in
                            Button(action: {
                                onSelect(exercise)
                                dismiss()
                            }) {
                                HStack(spacing: 16) {
                                    ExerciseMediaView(name: exercise, size: 50, contentMode: .fill)
                                    
                                    Text(exercise)
                                        .font(.headline)
                                        .foregroundStyle(AppTheme.textPrimary)
                                    
                                    Spacer()
                                    
                                    Image(systemName: "plus.circle.fill")
                                        .foregroundStyle(AppTheme.electricBlue)
                                        .font(.title3)
                                }
                            }
                            .listRowBackground(AppTheme.cardBackground)
                            .listRowSeparatorTint(Color.white.opacity(0.1))
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Select Exercise")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(AppTheme.textSecondary)
                }
            }
        }
    }
}
