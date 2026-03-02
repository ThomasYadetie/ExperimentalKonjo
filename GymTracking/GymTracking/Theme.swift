import SwiftUI

// MARK: - App Theme
struct AppTheme {
    // Colors
    static let background = Color(red: 0.07, green: 0.07, blue: 0.12)
    static let cardBackground = Color(red: 0.12, green: 0.12, blue: 0.18)
    static let cardBackgroundLight = Color(red: 0.16, green: 0.16, blue: 0.22)
    
    static let electricBlue = Color(red: 0.25, green: 0.55, blue: 1.0)
    static let neonGreen = Color(red: 0.2, green: 0.9, blue: 0.4)
    static let hotPink = Color(red: 1.0, green: 0.25, blue: 0.5)
    static let amber = Color(red: 1.0, green: 0.75, blue: 0.2)
    static let purple = Color(red: 0.65, green: 0.35, blue: 1.0)
    
    static let textPrimary = Color.white
    static let textSecondary = Color(white: 0.6)
    static let textMuted = Color(white: 0.4)
    
    // Gradients
    static let blueGradient = LinearGradient(
        colors: [electricBlue, electricBlue.opacity(0.6)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let greenGradient = LinearGradient(
        colors: [neonGreen, neonGreen.opacity(0.6)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let pinkGradient = LinearGradient(
        colors: [hotPink, hotPink.opacity(0.6)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let purpleGradient = LinearGradient(
        colors: [purple, purple.opacity(0.6)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
}

// MARK: - Glass Card Modifier
struct GlassCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(AppTheme.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    )
            )
            .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
    }
}

extension View {
    func glassCard() -> some View {
        modifier(GlassCardModifier())
    }
}

// MARK: - Split Type (colors/icons shared by WorkoutListView, ProgressView, etc.)
extension SplitType {
    var color: Color {
        switch self {
        case .push: return AppTheme.electricBlue
        case .pull: return AppTheme.purple
        case .legs: return AppTheme.neonGreen
        case .other: return AppTheme.amber
        }
    }
    var icon: String {
        switch self {
        case .push: return "arrow.up.circle.fill"
        case .pull: return "arrow.down.circle.fill"
        case .legs: return "figure.walk"
        case .other: return "dumbbell.fill"
        }
    }
    static func color(for displaySplit: String) -> Color {
        SplitType(rawValue: displaySplit)?.color ?? AppTheme.amber
    }
    static func icon(for displaySplit: String) -> String {
        SplitType(rawValue: displaySplit)?.icon ?? "dumbbell.fill"
    }
}

// MARK: - Meal Type (colors/icons for DietListView)
extension MealType {
    var color: Color {
        switch self {
        case .breakfast: return AppTheme.amber
        case .lunch: return AppTheme.electricBlue
        case .dinner: return AppTheme.purple
        case .snack: return AppTheme.neonGreen
        }
    }
    var icon: String {
        switch self {
        case .breakfast: return "sunrise.fill"
        case .lunch: return "sun.max.fill"
        case .dinner: return "moon.fill"
        case .snack: return "leaf.fill"
        }
    }
}
