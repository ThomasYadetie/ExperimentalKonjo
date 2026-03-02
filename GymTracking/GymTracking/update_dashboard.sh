#!/bin/bash
cat << 'INNER_EOF' > /tmp/dashboard_patch.swift
import SwiftUI
import SwiftData

private enum WeekdayLabel {
    static let formatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "EEE"
        return f
    }()
}

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]

    @State private var showImport = false
    @State private var showLogWeight = false
    @State private var newWeight: String = ""

    // Cached bounded data, refreshed on appear
    @State private var recentWorkouts: [Workout] = []
    @State private var recentDiet: [DietEntry] = []
    @State private var recentWeights: [WeightEntry] = []

    // Derived properties cached in state
    @State private var todaysWorkouts: [Workout] = []
    @State private var todaysDiet: [DietEntry] = []
    @State private var weekWorkouts: [Workout] = []
    @State private var todaysCaloriesConsumed: Int = 0
    @State private var todaysProtein: Double = 0
    @State private var todaysCarbs: Double = 0
    @State private var todaysFat: Double = 0
    @State private var latestWeight: Double? = nil
    @State private var weeklyCounts: [Int] = [0, 0, 0, 0, 0, 0, 0]

    private func computeDerivedData() {
        let calendar = Calendar.current
        todaysWorkouts = recentWorkouts.filter { calendar.isDateInToday($0.date) }
        todaysDiet = recentDiet.filter { calendar.isDateInToday($0.date) }
        
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        weekWorkouts = recentWorkouts.filter { $0.date >= weekAgo }
        
        todaysCaloriesConsumed = todaysDiet.reduce(0) { $0 + $1.calories }
        todaysProtein = todaysDiet.reduce(0) { $0 + $1.protein }
        todaysCarbs = todaysDiet.reduce(0) { $0 + $1.carbs }
        todaysFat = todaysDiet.reduce(0) { $0 + $1.fat }
        latestWeight = recentWeights.first?.weight
        
        weeklyCounts = (0..<7).map { dayOffset in
            let date = calendar.date(byAdding: .day, value: -(6 - dayOffset), to: Date()) ?? Date()
            return weekWorkouts.filter { calendar.isDate($0.date, inSameDayAs: date) }.count
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    headerSection
                    statsGrid
                    macroSection
                    weeklyActivity
                    quickActions
                }
                .padding()
            }
            .background(AppTheme.background)
            .onAppear { refreshBoundedData() }
            .sheet(isPresented: $showImport) { ImportView() }
            .sheet(isPresented: $showLogWeight) { logWeightSheet }
        }
    }

    private func refreshBoundedData() {
        let calendar = Calendar.current
        let thirtyDaysAgo = calendar.date(byAdding: .day, value: -30, to: Date()) ?? Date()
        let ninetyDaysAgo = calendar.date(byAdding: .day, value: -90, to: Date()) ?? Date()

        let workoutDescriptor = FetchDescriptor<Workout>(
            predicate: #Predicate<Workout> { w in w.date >= thirtyDaysAgo },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        let dietDescriptor = FetchDescriptor<DietEntry>(
            predicate: #Predicate<DietEntry> { e in e.date >= thirtyDaysAgo },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        let weightDescriptor = FetchDescriptor<WeightEntry>(
            predicate: #Predicate<WeightEntry> { we in we.date >= ninetyDaysAgo },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )

        recentWorkouts = (try? modelContext.fetch(workoutDescriptor)) ?? []
        recentDiet = (try? modelContext.fetch(dietDescriptor)) ?? []
        recentWeights = (try? modelContext.fetch(weightDescriptor)) ?? []
        
        computeDerivedData()
    }

    private var logWeightSheet: some View {
// ...
INNER_EOF
