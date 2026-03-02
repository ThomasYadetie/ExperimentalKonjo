import Foundation
import SwiftData

@MainActor
enum WorkoutCSVExporter {
    static func makeCSVText(in context: ModelContext) -> String {
        let descriptor = FetchDescriptor<Workout>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        guard let allWorkouts = try? context.fetch(descriptor) else {
            return "Date,Workout Type,Split,Duration,Notes,Exercise Name,Sets,Reps,Weight,Difficulty\n"
        }
        
        var csv = "Date,Workout Type,Split,Duration,Notes,Exercise Name,Sets,Reps,Weight,Difficulty\n"
        let df = DateFormatter()
        df.dateStyle = .short
        
        for w in allWorkouts {
            let dateStr = df.string(from: w.date)
            let wType = w.type.replacingOccurrences(of: ",", with: " ")
            let wSplit = w.displaySplit.replacingOccurrences(of: ",", with: " ")
            let wNotes = w.notes
                .replacingOccurrences(of: ",", with: " ")
                .replacingOccurrences(of: "\n", with: " ")
            
            if w.exercises.isEmpty {
                csv += "\(dateStr),\(wType),\(wSplit),\(w.duration),\(wNotes),,,,,\n"
            } else {
                for ex in w.exercises {
                    let exName = ex.name.replacingOccurrences(of: ",", with: " ")
                    csv += "\(dateStr),\(wType),\(wSplit),\(w.duration),\(wNotes),\(exName),\(ex.sets),\(ex.reps),\(ex.weight),\(ex.difficulty)\n"
                }
            }
        }
        
        return csv
    }
}

