import SwiftUI
import SwiftData

@main
struct GymTrackingApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
        .modelContainer(for: [Workout.self, Exercise.self, ExerciseSet.self, DietEntry.self, UserProfile.self, WeightEntry.self])
    }
}
