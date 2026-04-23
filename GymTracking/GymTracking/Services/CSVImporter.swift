import Foundation
import SwiftData

@MainActor
class CSVImporter {
    enum ImportType { case workout, diet }
    
    struct ImportResult {
        let successCount: Int // Total rows/exercises
        let workoutCount: Int
        let errorCount: Int
        let errors: [String]
    }
    
    // MARK: - Workout Import
    // Supports both legacy format (one row per exercise) and per-set format (one row per set).
    // When multiple rows share the same date + exercise name, they are grouped as sets of a single Exercise.
    static func importWorkouts(from content: String, context: ModelContext) -> ImportResult {
        let parsed = CSVParser.parse(content: content)
        var successCount = 0, errorCount = 0, errors: [String] = []
        var workoutsByDate: [String: Workout] = [:]
        var exerciseNamesByDate: [String: [String]] = [:]
        // Track exercises by date+name so multiple rows merge as sets
        var exercisesByKey: [String: Exercise] = [:]
        
        for (index, row) in parsed.rows.enumerated() {
            let rowNum = index + 2
            
            guard let name = row["exercise type"] ?? row["exercise"] ?? row["name"] ?? row["exercise name"],
                  !name.isEmpty else {
                errors.append("Row \(rowNum): Missing exercise name")
                errorCount += 1
                continue
            }
            
            let dateStr = row["date"] ?? ""
            guard let date = parseDate(dateStr) else {
                errors.append("Row \(rowNum): Invalid date format '\(dateStr)'")
                errorCount += 1
                continue
            }
            let dateKey = formatDateKey(date)
            let reps = Int(row["reps"] ?? "0") ?? 0
            let weight = Double(row["weight (lbs)"] ?? row["weight"] ?? "0") ?? 0
            let difficulty = row["difficulty"] ?? row["intensity"] ?? "5"
            
            // Key to group rows into the same Exercise (same date + same exercise name)
            let exerciseKey = "\(dateKey)|\(name.lowercased())"
            
            if let existingExercise = exercisesByKey[exerciseKey] {
                // Add another set to the existing exercise
                let newSet = ExerciseSet(reps: reps, weight: weight, difficulty: difficulty, exercise: existingExercise)
                existingExercise.exerciseSets.append(newSet)
                existingExercise.sets = existingExercise.exerciseSets.count
            } else {
                // Create new exercise
                let exercise = Exercise(date: date, name: name, sets: 1, reps: reps, weight: weight, difficulty: difficulty)
                
                // Create the first ExerciseSet
                let firstSet = ExerciseSet(reps: reps, weight: weight, difficulty: difficulty, exercise: exercise)
                exercise.exerciseSets.append(firstSet)
                
                // Track exercise names for split auto-detection
                exerciseNamesByDate[dateKey, default: []].append(name)
                
                if let workout = workoutsByDate[dateKey] {
                    workout.exercises.append(exercise)
                    exercise.workout = workout
                } else {
                    let workout = Workout(date: date, type: "Strength", splitType: SplitType.other.rawValue, duration: 0, exercises: [exercise])
                    exercise.workout = workout
                    workoutsByDate[dateKey] = workout
                    context.insert(workout)
                }
                
                exercisesByKey[exerciseKey] = exercise
            }
            successCount += 1
        }
        
        // Auto-detect split type for each workout from exercise names
        for (dateKey, workout) in workoutsByDate {
            let names = exerciseNamesByDate[dateKey] ?? []
            workout.splitType = SplitType.detect(from: names).rawValue
        }
        
        try? context.save()
        return ImportResult(successCount: successCount, workoutCount: workoutsByDate.count, errorCount: errorCount, errors: errors)
    }
    
    // MARK: - Diet Import
    static func importDiet(from content: String, context: ModelContext) -> ImportResult {
        let parsed = CSVParser.parse(content: content)
        var successCount = 0, errorCount = 0, errors: [String] = []
        
        for (index, row) in parsed.rows.enumerated() {
            let rowNum = index + 2
            guard let foodName = row["food"] ?? row["food name"] ?? row["item"] ?? row["name"],
                  !foodName.isEmpty else {
                errors.append("Row \(rowNum): Missing food name")
                errorCount += 1
                continue
            }
            
            let dateStr = row["date"] ?? ""
            guard let date = parseDate(dateStr) else {
                errors.append("Row \(rowNum): Invalid date format '\(dateStr)'")
                errorCount += 1
                continue
            }
            let mealType = normalizeMealType(row["meal"] ?? row["meal type"] ?? row["type"] ?? "Lunch")
            let calories = Int(row["calories"] ?? row["cals"] ?? row["kcal"] ?? "0") ?? 0
            let protein = Double(row["protein"] ?? row["protein (g)"] ?? "0") ?? 0
            let carbs = Double(row["carbs"] ?? row["carbohydrates"] ?? row["carbs (g)"] ?? "0") ?? 0
            let fat = Double(row["fat"] ?? row["fats"] ?? row["fat (g)"] ?? "0") ?? 0
            let notes = row["notes"] ?? row["description"] ?? ""
            
            let entry = DietEntry(date: date, mealType: mealType, foodName: foodName, calories: calories, protein: protein, carbs: carbs, fat: fat, notes: notes)
            context.insert(entry)
            successCount += 1
        }
        try? context.save()
        return ImportResult(successCount: successCount, workoutCount: 0, errorCount: errorCount, errors: errors)
    }
    
    // MARK: - Helpers (reuse formatters; creating DateFormatter is expensive)
    private static let dateFormatters: [DateFormatter] = {
        ["MM/dd/yyyy", "yyyy-MM-dd", "dd/MM/yyyy", "M/d/yyyy", "MM-dd-yyyy", "yyyy/MM/dd", "MM/dd/yy", "yyyy-MM-dd'T'HH:mm:ssZ", "yyyy-MM-dd'T'HH:mm:ss.SSSZ"].map { format in
            let f = DateFormatter()
            f.dateFormat = format
            f.locale = Locale(identifier: "en_US_POSIX")
            // Ensure 2-digit years are parsed into the current century (e.g., 26 -> 2026)
            if format.contains("yy") && !format.contains("yyyy") {
                f.twoDigitStartDate = Calendar.current.date(from: DateComponents(year: 2000))
            }
            return f
        }
    }()
    
    private static let isoFormatter = ISO8601DateFormatter()
    private static let dateKeyFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    private static func parseDate(_ string: String) -> Date? {
        let trimmed = string.trimmingCharacters(in: .whitespaces)
        if let d = isoFormatter.date(from: trimmed) { return d }
        for formatter in dateFormatters {
            if let date = formatter.date(from: trimmed) { return date }
        }
        return nil
    }

    private static func formatDateKey(_ date: Date) -> String {
        dateKeyFormatter.string(from: date)
    }
    
    private static func normalizeMealType(_ value: String) -> String {
        switch value.lowercased().trimmingCharacters(in: .whitespaces) {
        case "breakfast", "morning": return MealType.breakfast.rawValue
        case "lunch", "afternoon": return MealType.lunch.rawValue
        case "dinner", "evening": return MealType.dinner.rawValue
        case "snack", "snacks": return MealType.snack.rawValue
        default: return value.capitalized
        }
    }
}

// MARK: - Export

@MainActor
enum WorkoutCSVExporter {
    /// RFC 4180: if a field contains a comma, quote, or newline, wrap it in double-quotes
    /// and escape any internal double-quotes by doubling them.
    private static func csvEscape(_ field: String) -> String {
        if field.contains(",") || field.contains("\"") || field.contains("\n") {
            let escaped = field.replacingOccurrences(of: "\"", with: "\"\"")
            return "\"\(escaped)\""
        }
        return field
    }
    
    static func makeCSVText(in context: ModelContext) -> String {
        let descriptor = FetchDescriptor<Workout>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        guard let allWorkouts = try? context.fetch(descriptor) else {
            return "Date,Workout Type,Split,Duration,Notes,Exercise Name,Set#,Reps,Weight,Difficulty\n"
        }
        
        var csv = "Date,Workout Type,Split,Duration,Notes,Exercise Name,Set#,Reps,Weight,Difficulty\n"
        let df = DateFormatter()
        df.dateFormat = "MM/dd/yyyy"
        df.locale = Locale(identifier: "en_US_POSIX")
        
        for w in allWorkouts {
            let dateStr = df.string(from: w.date)
            let wType = csvEscape(w.type)
            let wSplit = csvEscape(w.displaySplit)
            let wNotes = csvEscape(w.notes)
            
            if w.exercises.isEmpty {
                csv += "\(dateStr),\(wType),\(wSplit),\(w.duration),\(wNotes),,,,\n"
            } else {
                for ex in w.exercises {
                    let exName = csvEscape(ex.name)
                    let sets = ex.exerciseSets
                    
                    if sets.isEmpty {
                        // Fallback: use summary fields for legacy exercises without per-set data
                        csv += "\(dateStr),\(wType),\(wSplit),\(w.duration),\(wNotes),\(exName),1,\(ex.reps),\(ex.weight),\(ex.difficulty)\n"
                    } else {
                        for (setIndex, s) in sets.enumerated() {
                            csv += "\(dateStr),\(wType),\(wSplit),\(w.duration),\(wNotes),\(exName),\(setIndex + 1),\(s.reps),\(s.weight),\(s.difficulty)\n"
                        }
                    }
                }
            }
        }
        
        return csv
    }
}
