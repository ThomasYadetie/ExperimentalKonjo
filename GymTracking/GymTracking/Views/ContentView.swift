import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem { Label("Dashboard", systemImage: "chart.bar.fill") }
                .tag(0)
            WorkoutListView()
                .tabItem { Label("Workouts", systemImage: "dumbbell.fill") }
                .tag(1)
            WorkoutPlansView(selectedTab: $selectedTab)
                .tabItem { Label("Plans", systemImage: "calendar.badge.plus") }
                .tag(2)
            ProgressView()
                .tabItem { Label("Progress", systemImage: "chart.line.uptrend.xyaxis") }
                .tag(3)
            DietListView()
                .tabItem { Label("Diet", systemImage: "fork.knife") }
                .tag(4)
        }
        .tint(AppTheme.electricBlue)
    }
}
