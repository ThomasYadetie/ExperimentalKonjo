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

// MARK: - Localization
enum Language: String, CaseIterable, Codable {
    case english = "en"
    case amharic = "am"
    
    var displayName: String {
        switch self {
        case .english: return "English"
        case .amharic: return "አማርኛ"
        }
    }
}

class LocalizationManager {
    static let shared = LocalizationManager()
    
    private let translations: [Language: [String: String]] = [
        .english: [
            "workouts_title": "Workouts",
            "exercises_title": "Exercises",
            "meals_title": "Meals",
            "consumed_title": "Consumed",
            "weight_title": "Weight",
            "this_week_title": "This Week",
            "cal_goal_title": "Cal Goal",
            "pro_goal_title": "Pro Goal",
            "weekly_activity_title": "Weekly Activity",
            "quick_actions_title": "Quick Actions",
            "import_csv_btn": "Import CSV",
            "export_workouts_btn": "Export Workouts (CSV)",
            "data_section_title": "Data",
            "save_profile_btn": "Save Profile",
            "name_placeholder": "Name",
            "age_placeholder": "Age",
            "weight_placeholder": "Weight (lbs)",
            "height_placeholder": "Height (in)",
            "cal_goal_placeholder": "Cal Goal",
            "pro_goal_placeholder": "Protein Goal (g)",
            "add_workout_btn": "New Workout",
            "edit_workout_btn": "Edit Workout",
            "update_workout_btn": "Update",
            "cancel_btn": "Cancel",
            "save_btn": "Save",
            "workout_info_header": "Workout Info",
            "date_picker_label": "Date",
            "type_picker_label": "Type",
            "split_picker_label": "Split",
            "duration_placeholder": "Duration (min)",
            "notes_placeholder": "Notes",
            "sets_label": "Sets",
            "reps_label": "Reps",
            "weight_label": "Weight",
            "difficulty_label": "Difficulty",
            "no_workouts_found": "No Workouts Found",
            "try_different_filter": "Try a different filter or add a workout.",
            "delete_all_title": "Delete All History?",
            "delete_all_btn": "Delete All",
            "delete_warning": "Doing so will erase all progress. This action cannot be undone.\n\nTip: You can swipe on an individual workout to remove only that entry.",
            "expected_columns_header": "Expected Columns",
            "date_format_hint": "Date (MM/DD/YYYY)",
            "import_instruction": "Please ensure your CSV file follows the format below.",
            "success_import_msg": "exercises imported into",
            "success_workouts_msg": "workouts",
            "success_diet_msg": "diet entries imported successfully",
            "invalid_file_err": "Could not read file",
            "athlete_name": "Athlete",
            "today_macros_title": "Today's Macros",
            "protein_label": "Protein",
            "carbs_label": "Carbs",
            "fat_label": "Fat",
            "push_label": "Push",
            "pull_label": "Pull",
            "legs_label": "Legs",
            "other_label": "Other",
            "food_label": "Food / Item",
            "calories_label": "Calories",
            "dashboard_tab": "Dashboard",
            "plans_tab": "Plans",
            "progress_tab": "Progress",
            "diet_tab": "Diet",
            "plans_header": "Workout Plans",
            "plans_subtitle": "Choose a split that fits your schedule",
            "back_btn": "Back",
            "start_plan_btn": "Start This Plan",
            "day_label": "Day",
            "plan_saved_title": "Plan Saved!",
            "plan_saved_msg": "Your workouts have been added. Check the Workouts tab to see them.",
            "all_time_stats": "All-Time Stats",
            "total_workouts": "Total Workouts",
            "meals_logged": "Meals Logged",
            "progress_title": "Progress",
            "weight_trend": "Weight Trend",
            "log_weight_tip": "Log your body weight on the Dashboard to see trends here.",
            "current_label": "Current",
            "total_change": "Total Change",
            "overview_label": "Overview",
            "sessions_label": "Sessions",
            "volume_trend": "Volume Trend",
            "perf_trends": "Performance Trends",
            "keep_working_tip": "Keep working out to see exercise-specific progress trends.",
            "latest_label": "Latest",
            "total_reps": "Total reps",
            "all_filter": "All",
            "start_workout_label": "Start a workout"
        ],
        .amharic: [
            "workouts_title": "ልምምዶች",
            "exercises_title": "እንቅስቃሴዎች",
            "meals_title": "ምግቦች",
            "consumed_title": "የተወሰደ",
            "weight_title": "ክብደት",
            "this_week_title": "በዚህ ሳምንት",
            "cal_goal_title": "የካሎሪ ግብ",
            "pro_goal_title": "የፕሮቲን ግብ",
            "weekly_activity_title": "ሳምንታዊ እንቅስቃሴ",
            "quick_actions_title": "ፈጣን እርምጃዎች",
            "import_csv_btn": "CSV አስገባ",
            "export_workouts_btn": "ልምምዶችን ላክ (CSV)",
            "data_section_title": "መረጃ",
            "save_profile_btn": "ፕሮፋይል አስቀምጥ",
            "name_placeholder": "ስም",
            "age_placeholder": "ዕድሜ",
            "weight_placeholder": "ክብደት (በፓውንድ)",
            "height_placeholder": "ቁመት (በኢንች)",
            "cal_goal_placeholder": "የካሎሪ ግብ",
            "pro_goal_placeholder": "የፕሮቲን ግብ (በግራም)",
            "add_workout_btn": "አዲስ ልምምድ",
            "edit_workout_btn": "ልምምድ አድስ",
            "update_workout_btn": "አድስ",
            "cancel_btn": "ሰርዝ",
            "save_btn": "አስቀምጥ",
            "workout_info_header": "የልምምድ መረጃ",
            "date_picker_label": "ቀን",
            "type_picker_label": "ዓይነት",
            "split_picker_label": "ክፍል",
            "duration_placeholder": "ቆይታ (በደቂቃ)",
            "notes_placeholder": "ማስታወሻ",
            "sets_label": "ዙሮች",
            "reps_label": "ድግግሞሽ",
            "weight_label": "ክብደት",
            "difficulty_label": "ክብደት (ከ1-10)",
            "no_workouts_found": "ምንም ልምምድ አልተገኘም",
            "try_different_filter": "የተለየ ማጣሪያ ይሞክሩ ወይም ልምምድ ይጨምሩ።",
            "delete_all_title": "ሁሉንም ታሪክ ይጥፉ?",
            "delete_all_btn": "ሁሉንም አጥፋ",
            "delete_warning": "ይህንን ማድረግ ሁሉንም እድገት ያጠፋል. ይህ እርምጃ ሊቀለበስ አይችልም. \n\nጠቃሚ ምክር: አንድን ልምምድ ብቻ ለማስወገድ በልምምዱ ላይ ያንሸራትቱ.",
            "expected_columns_header": "የሚጠበቁ ዓምዶች",
            "date_format_hint": "ቀን (ወር/ቀን/ዓመተ ምህረት)",
            "import_instruction": "እባክዎ የCSV ፋይልዎ ከዚህ በታች ያለውን ቅርጸት መከተሉን ያረጋግጡ.",
            "success_import_msg": "እንቅስቃሴዎች ወደ",
            "success_workouts_msg": "ልምምዶች ገብተዋል",
            "success_diet_msg": "የምግብ መረጃዎች በተሳካ ሁኔታ ገብተዋል",
            "invalid_file_err": "ፋይሉን ማንበብ አልተቻለም",
            "athlete_name": "አትሌት",
            "today_macros_title": "የዛሬ ማክሮዎች",
            "protein_label": "ፕሮቲን",
            "carbs_label": "ካርቦሃይድሬት",
            "fat_label": "ስብ",
            "push_label": "ፑሽ (ገፋ)",
            "pull_label": "ፑል (ሳብ)",
            "legs_label": "እግር",
            "other_label": "ሌላ",
            "food_label": "ምግብ / ዓይነት",
            "calories_label": "ካሎሪ",
            "dashboard_tab": "ዳሽቦርድ",
            "plans_tab": "ፕላኖች",
            "progress_tab": "እድገት",
            "diet_tab": "አመጋገብ",
            "plans_header": "የልምምድ ፕላኖች",
            "plans_subtitle": "ለፕሮግራምዎ የሚስማማውን ይምረጡ",
            "back_btn": "ተመለስ",
            "start_plan_btn": "ይህንን ፕላን ጀምር",
            "day_label": "ቀን",
            "plan_saved_title": "ፕላኑ ተቀምጧል!",
            "plan_saved_msg": "ልምምዶችዎ ተጨምረዋል. ለማየት 'ልምምዶች' የሚለውን ይጫኑ.",
            "all_time_stats": "የሁልጊዜ መረጃ",
            "total_workouts": "ጠቅላላ ልምምዶች",
            "meals_logged": "የተመዘገቡ ምግቦች",
            "progress_title": "እድገት",
            "weight_trend": "የክብደት ለውጥ",
            "log_weight_tip": "ለውጡን ለማየት ክብደትዎን ዳሽቦርድ ላይ ይመዝግቡ።",
            "current_label": "የአሁኑ",
            "total_change": "ጠቅላላ ለውጥ",
            "overview_label": "አጠቃላይ እይታ",
            "sessions_label": "ልምምዶች",
            "volume_trend": "የድምር ለውጥ",
            "perf_trends": "የክዋኔ ለውጥ",
            "keep_working_tip": "የእንቅስቃሴ ለውጦችን ለማየት እንቅስቃሴዎችን መስራትዎን ይቀጥሉ።",
            "prev_label": "ያለፈው",
            "latest_label": "የአሁኑ",
            "total_reps": "ጠቅላላ ድግግሞሽ",
            "all_filter": "ሁሉም",
            "start_workout_label": "ልምምድ ጀምር"
        ]
    ]
    
    func localizedString(for key: String, language: String) -> String {
        let lang = Language(rawValue: language) ?? .english
        return translations[lang]?[key] ?? key
    }
}

extension String {
    func localized(_ language: String) -> String {
        LocalizationManager.shared.localizedString(for: self, language: language)
    }
}
