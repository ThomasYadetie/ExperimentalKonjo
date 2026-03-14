import SwiftUI
import SwiftData

struct ContentView: View {
    @Query private var profiles: [UserProfile]
    @State private var selectedTab = 0
    
    var body: some View {
        let lang = profiles.first?.preferredLanguage ?? "en"
        return TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem { Label("dashboard_tab".localized(lang), systemImage: "chart.bar.fill") }
                .tag(0)
            WorkoutListView()
                .tabItem { Label("workouts_title".localized(lang), systemImage: "dumbbell.fill") }
                .tag(1)
            WorkoutPlansView(selectedTab: $selectedTab)
                .tabItem { Label("plans_tab".localized(lang), systemImage: "calendar.badge.plus") }
                .tag(2)
            ProgressView()
                .tabItem { Label("progress_tab".localized(lang), systemImage: "chart.line.uptrend.xyaxis") }
                .tag(3)
            DietListView()
                .tabItem { Label("diet_tab".localized(lang), systemImage: "fork.knife") }
                .tag(4)
        }
        .tint(AppTheme.electricBlue)
    }
}
