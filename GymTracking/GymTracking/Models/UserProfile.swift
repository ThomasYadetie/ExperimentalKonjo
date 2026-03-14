import Foundation
import SwiftData

@Model
final class UserProfile {
    var name: String
    var age: Int
    var weight: Double
    var height: Double
    var dailyCalorieGoal: Int
    var dailyProteinGoal: Double
    var preferredLanguage: String
    var hasCompletedOnboarding: Bool
    
    init(name: String = "", age: Int = 25, weight: Double = 160, height: Double = 70, dailyCalorieGoal: Int = 2000, dailyProteinGoal: Double = 150, preferredLanguage: String = "en", hasCompletedOnboarding: Bool = false) {
        self.name = name
        self.age = age
        self.weight = weight
        self.height = height
        self.dailyCalorieGoal = dailyCalorieGoal
        self.dailyProteinGoal = dailyProteinGoal
        self.preferredLanguage = preferredLanguage
        self.hasCompletedOnboarding = hasCompletedOnboarding
    }
}
