import Foundation
import SwiftData

enum MealType: String, Codable, CaseIterable {
    case breakfast = "Breakfast"
    case lunch = "Lunch"
    case dinner = "Dinner"
    case snack = "Snack"
}

@Model
final class DietEntry {
    var date: Date
    var mealType: String
    var foodName: String
    var calories: Int
    var protein: Double
    var carbs: Double
    var fat: Double
    var notes: String
    
    init(date: Date = .now, mealType: String = MealType.lunch.rawValue, foodName: String = "", calories: Int = 0, protein: Double = 0, carbs: Double = 0, fat: Double = 0, notes: String = "") {
        self.date = date
        self.mealType = mealType
        self.foodName = foodName
        self.calories = calories
        self.protein = protein
        self.carbs = carbs
        self.fat = fat
        self.notes = notes
    }
}

extension DietEntry {
    var meal: MealType {
        get { MealType(rawValue: mealType) ?? .lunch }
        set { mealType = newValue.rawValue }
    }
}
