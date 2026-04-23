import Foundation

// MARK: - Workout Plan Data Structures

struct PlannedExercise: Identifiable {
    let id = UUID()
    let name: String
    let sets: Int
    let reps: String       // target reps per set
    let restSeconds: Int
}

struct PlanDay: Identifiable {
    let id = UUID()
    let dayNumber: Int
    let title: String
    let focusMuscles: String
    let icon: String
    let color: String  // Theme color key
    let exercises: [PlannedExercise]
}

struct WorkoutPlan: Identifiable {
    let id = UUID()
    let name: String
    let daysPerWeek: Int
    let description: String
    let days: [PlanDay]
}

// MARK: - Curated Plans

enum WorkoutPlanCatalog {
    
    // MARK: 3-Day Push / Pull / Legs
    static let threeDaySplit = WorkoutPlan(
        name: "Push / Pull / Legs",
        daysPerWeek: 3,
        description: "The classic 3-day split. Hit every muscle group once per week with high volume per session.",
        days: [
            PlanDay(
                dayNumber: 1,
                title: "Push Day",
                focusMuscles: "Chest, Shoulders, Triceps",
                icon: "arrow.up.circle.fill",
                color: "blue",
                exercises: [
                    PlannedExercise(name: "Barbell Bench Press", sets: 4, reps: "6-8", restSeconds: 120),
                    PlannedExercise(name: "Dumbbell Incline Bench Press", sets: 3, reps: "8-10", restSeconds: 90),
                    PlannedExercise(name: "Dumbbell Seated Shoulder Press", sets: 3, reps: "8-10", restSeconds: 90),
                    PlannedExercise(name: "Cable Seated Chest Fly", sets: 3, reps: "10-12", restSeconds: 60),
                    PlannedExercise(name: "Dumbbell Lateral Raise", sets: 3, reps: "12-15", restSeconds: 60),
                    PlannedExercise(name: "Cable Pushdown", sets: 3, reps: "10-12", restSeconds: 60)
                ]
            ),
            PlanDay(
                dayNumber: 2,
                title: "Pull Day",
                focusMuscles: "Back, Biceps, Rear Delts",
                icon: "arrow.down.circle.fill",
                color: "purple",
                exercises: [
                    PlannedExercise(name: "Barbell Deadlift", sets: 4, reps: "5-6", restSeconds: 150),
                    PlannedExercise(name: "Barbell Bent Over Row", sets: 4, reps: "6-8", restSeconds: 120),
                    PlannedExercise(name: "Cable Wide Grip Lat Pulldown", sets: 3, reps: "8-10", restSeconds: 90),
                    PlannedExercise(name: "Cable Seated Row", sets: 3, reps: "10-12", restSeconds: 90),
                    PlannedExercise(name: "Cable Standing Face Pull", sets: 3, reps: "12-15", restSeconds: 60),
                    PlannedExercise(name: "Barbell Curl", sets: 3, reps: "10-12", restSeconds: 60)
                ]
            ),
            PlanDay(
                dayNumber: 3,
                title: "Leg Day",
                focusMuscles: "Quads, Hamstrings, Glutes, Calves",
                icon: "figure.walk",
                color: "green",
                exercises: [
                    PlannedExercise(name: "Barbell Squat", sets: 4, reps: "6-8", restSeconds: 150),
                    PlannedExercise(name: "Barbell Romanian Deadlift", sets: 3, reps: "8-10", restSeconds: 120),
                    PlannedExercise(name: "Sled 45 Leg Press", sets: 3, reps: "10-12", restSeconds: 90),
                    PlannedExercise(name: "Lever Leg Extension", sets: 3, reps: "12-15", restSeconds: 60),
                    PlannedExercise(name: "Lever Lying Leg Curl", sets: 3, reps: "10-12", restSeconds: 60),
                    PlannedExercise(name: "Standing Calf Raise", sets: 4, reps: "12-15", restSeconds: 60)
                ]
            )
        ]
    )
    
    // MARK: 4-Day Split
    static let fourDaySplit = WorkoutPlan(
        name: "4-Day Body Split",
        daysPerWeek: 4,
        description: "A balanced 4-day split targeting each major muscle group. Perfect for intermediate lifters.",
        days: [
            PlanDay(
                dayNumber: 1,
                title: "Chest & Triceps",
                focusMuscles: "Chest, Triceps",
                icon: "arrow.up.circle.fill",
                color: "blue",
                exercises: [
                    PlannedExercise(name: "Barbell Bench Press", sets: 4, reps: "6-8", restSeconds: 120),
                    PlannedExercise(name: "Dumbbell Incline Bench Press", sets: 3, reps: "8-10", restSeconds: 90),
                    PlannedExercise(name: "Lever Pec Deck Fly", sets: 3, reps: "10-12", restSeconds: 60),
                    PlannedExercise(name: "Chest Dip", sets: 3, reps: "8-10", restSeconds: 90),
                    PlannedExercise(name: "Barbell Reverse Grip Skullcrusher", sets: 3, reps: "10-12", restSeconds: 60),
                    PlannedExercise(name: "Cable Pushdown", sets: 3, reps: "12-15", restSeconds: 60)
                ]
            ),
            PlanDay(
                dayNumber: 2,
                title: "Back & Biceps",
                focusMuscles: "Back, Biceps",
                icon: "arrow.down.circle.fill",
                color: "purple",
                exercises: [
                    PlannedExercise(name: "Barbell Deadlift", sets: 4, reps: "5-6", restSeconds: 150),
                    PlannedExercise(name: "Barbell Bent Over Row", sets: 4, reps: "6-8", restSeconds: 120),
                    PlannedExercise(name: "Cable Wide Grip Lat Pulldown", sets: 3, reps: "8-10", restSeconds: 90),
                    PlannedExercise(name: "Cable Seated Row", sets: 3, reps: "10-12", restSeconds: 90),
                    PlannedExercise(name: "Ez Barbell Curl", sets: 3, reps: "10-12", restSeconds: 60),
                    PlannedExercise(name: "Dumbbell Hammer Curl", sets: 3, reps: "12-15", restSeconds: 60)
                ]
            ),
            PlanDay(
                dayNumber: 3,
                title: "Legs",
                focusMuscles: "Quads, Hamstrings, Glutes, Calves",
                icon: "figure.walk",
                color: "green",
                exercises: [
                    PlannedExercise(name: "Barbell Squat", sets: 4, reps: "6-8", restSeconds: 150),
                    PlannedExercise(name: "Sled 45 Leg Press", sets: 3, reps: "10-12", restSeconds: 90),
                    PlannedExercise(name: "Barbell Romanian Deadlift", sets: 3, reps: "8-10", restSeconds: 120),
                    PlannedExercise(name: "Lever Leg Extension", sets: 3, reps: "12-15", restSeconds: 60),
                    PlannedExercise(name: "Lever Lying Leg Curl", sets: 3, reps: "10-12", restSeconds: 60),
                    PlannedExercise(name: "Seated Calf Raise", sets: 4, reps: "15-20", restSeconds: 45)
                ]
            ),
            PlanDay(
                dayNumber: 4,
                title: "Shoulders & Abs",
                focusMuscles: "Shoulders, Core",
                icon: "figure.core.training",
                color: "amber",
                exercises: [
                    PlannedExercise(name: "Barbell Standing Military Press", sets: 4, reps: "6-8", restSeconds: 120),
                    PlannedExercise(name: "Dumbbell Lateral Raise", sets: 3, reps: "12-15", restSeconds: 60),
                    PlannedExercise(name: "Cable Standing Face Pull", sets: 3, reps: "12-15", restSeconds: 60),
                    PlannedExercise(name: "Lever Seated Reverse Fly", sets: 3, reps: "12-15", restSeconds: 60),
                    PlannedExercise(name: "Dumbbell Arnold Press", sets: 3, reps: "8-10", restSeconds: 90),
                    PlannedExercise(name: "Cable Front Raise", sets: 3, reps: "12-15", restSeconds: 60)
                ]
            )
        ]
    )
    
    // MARK: 5-Day Bro Split
    static let fiveDaySplit = WorkoutPlan(
        name: "5-Day Bro Split",
        daysPerWeek: 5,
        description: "Dedicate an entire day to each muscle group for maximum volume and focus.",
        days: [
            PlanDay(
                dayNumber: 1,
                title: "Chest",
                focusMuscles: "Chest",
                icon: "arrow.up.circle.fill",
                color: "blue",
                exercises: [
                    PlannedExercise(name: "Barbell Bench Press", sets: 4, reps: "6-8", restSeconds: 120),
                    PlannedExercise(name: "Dumbbell Incline Bench Press", sets: 4, reps: "8-10", restSeconds: 90),
                    PlannedExercise(name: "Dumbbell Decline Bench Press", sets: 3, reps: "8-10", restSeconds: 90),
                    PlannedExercise(name: "Cable Seated Chest Fly", sets: 3, reps: "10-12", restSeconds: 60),
                    PlannedExercise(name: "Cable Standing Fly", sets: 3, reps: "12-15", restSeconds: 60),
                    PlannedExercise(name: "Push Ups", sets: 3, reps: "To Failure", restSeconds: 60)
                ]
            ),
            PlanDay(
                dayNumber: 2,
                title: "Back",
                focusMuscles: "Back, Traps",
                icon: "arrow.down.circle.fill",
                color: "purple",
                exercises: [
                    PlannedExercise(name: "Barbell Deadlift", sets: 4, reps: "5-6", restSeconds: 150),
                    PlannedExercise(name: "Pull Up", sets: 4, reps: "6-10", restSeconds: 120),
                    PlannedExercise(name: "Barbell Bent Over Row", sets: 4, reps: "6-8", restSeconds: 120),
                    PlannedExercise(name: "Cable Seated Row", sets: 3, reps: "10-12", restSeconds: 90),
                    PlannedExercise(name: "Cable Straight Arm Pulldown", sets: 3, reps: "12-15", restSeconds: 60),
                    PlannedExercise(name: "Barbell Shrug", sets: 3, reps: "10-12", restSeconds: 60)
                ]
            ),
            PlanDay(
                dayNumber: 3,
                title: "Shoulders",
                focusMuscles: "Front, Side & Rear Delts",
                icon: "figure.arms.open",
                color: "amber",
                exercises: [
                    PlannedExercise(name: "Barbell Overhead Press", sets: 4, reps: "6-8", restSeconds: 120),
                    PlannedExercise(name: "Arnold Press", sets: 3, reps: "8-10", restSeconds: 90),
                    PlannedExercise(name: "Dumbbell Lateral Raise", sets: 4, reps: "12-15", restSeconds: 60),
                    PlannedExercise(name: "Cable Lateral Raise", sets: 3, reps: "12-15", restSeconds: 60),
                    PlannedExercise(name: "Face Pull", sets: 3, reps: "12-15", restSeconds: 60),
                    PlannedExercise(name: "Rear Delt Fly Machine", sets: 3, reps: "12-15", restSeconds: 60)
                ]
            ),
            PlanDay(
                dayNumber: 4,
                title: "Legs",
                focusMuscles: "Quads, Hamstrings, Glutes, Calves",
                icon: "figure.walk",
                color: "green",
                exercises: [
                    PlannedExercise(name: "Barbell Back Squat", sets: 4, reps: "6-8", restSeconds: 150),
                    PlannedExercise(name: "Front Squat", sets: 3, reps: "8-10", restSeconds: 120),
                    PlannedExercise(name: "Romanian Deadlift", sets: 3, reps: "8-10", restSeconds: 120),
                    PlannedExercise(name: "Leg Extension Machine", sets: 3, reps: "12-15", restSeconds: 60),
                    PlannedExercise(name: "Lying Leg Curl Machine", sets: 3, reps: "10-12", restSeconds: 60),
                    PlannedExercise(name: "Standing Calf Raise", sets: 4, reps: "12-15", restSeconds: 60)
                ]
            ),
            PlanDay(
                dayNumber: 5,
                title: "Arms & Abs",
                focusMuscles: "Biceps, Triceps, Core",
                icon: "figure.core.training",
                color: "pink",
                exercises: [
                    PlannedExercise(name: "Ez Barbell Curl", sets: 3, reps: "8-10", restSeconds: 90),
                    PlannedExercise(name: "Barbell Close Grip Bench Press", sets: 3, reps: "8-10", restSeconds: 90),
                    PlannedExercise(name: "Dumbbell Incline Biceps Curl", sets: 3, reps: "10-12", restSeconds: 60),
                    PlannedExercise(name: "Barbell Reverse Grip Skullcrusher", sets: 3, reps: "10-12", restSeconds: 60),
                    PlannedExercise(name: "Dumbbell Hammer Curl", sets: 3, reps: "12-15", restSeconds: 60),
                    PlannedExercise(name: "Cable Pushdown", sets: 3, reps: "12-15", restSeconds: 60)
                ]
            )
        ]
    )

    // MARK: - New Community Plans
    
    static let fullBodyThreeDay = WorkoutPlan(
        name: "3-Day Full Body",
        daysPerWeek: 3,
        description: "A comprehensive full-body routine performed three times a week for maximum stimulus.",
        days: [
            PlanDay(dayNumber: 1, title: "Full Body A", focusMuscles: "All", icon: "figure.arms.open", color: "blue", exercises: [
                PlannedExercise(name: "Dumbbell Deadlift", sets: 3, reps: "8-12", restSeconds: 90),
                PlannedExercise(name: "Suspended Push Up", sets: 3, reps: "8-12", restSeconds: 60),
                PlannedExercise(name: "Cable Bent Over Row", sets: 3, reps: "8-12", restSeconds: 60),
                PlannedExercise(name: "Band Lateral Raise", sets: 3, reps: "12-15", restSeconds: 60),
                PlannedExercise(name: "Side Bend", sets: 3, reps: "15-20", restSeconds: 60)
            ]),
            PlanDay(dayNumber: 3, title: "Full Body B", focusMuscles: "All", icon: "figure.arms.open", color: "purple", exercises: [
                PlannedExercise(name: "Smith Stiff Legged Deadlift", sets: 3, reps: "8-12", restSeconds: 90),
                PlannedExercise(name: "Dumbbell Bench Press", sets: 3, reps: "8-12", restSeconds: 90),
                PlannedExercise(name: "Dumbbell Bent Over Reverse Row", sets: 3, reps: "8-12", restSeconds: 90),
                PlannedExercise(name: "Finger Curls", sets: 3, reps: "15-20", restSeconds: 60),
                PlannedExercise(name: "Band Kickback", sets: 3, reps: "12-15", restSeconds: 60)
            ]),
            PlanDay(dayNumber: 5, title: "Full Body C", focusMuscles: "All", icon: "figure.arms.open", color: "green", exercises: [
                PlannedExercise(name: "Dumbbell Stiff Leg Deadlift", sets: 3, reps: "8-12", restSeconds: 90),
                PlannedExercise(name: "Weighted Bench Dip", sets: 3, reps: "8-12", restSeconds: 90),
                PlannedExercise(name: "Cable Underhand Pulldown", sets: 3, reps: "8-12", restSeconds: 90),
                PlannedExercise(name: "Ez Bar Standing Overhead Press", sets: 3, reps: "8-12", restSeconds: 90),
                PlannedExercise(name: "Hanging Hollow Hold", sets: 3, reps: "30sec", restSeconds: 60)
            ])
        ]
    )
    
    static let upperLowerFourDay = WorkoutPlan(
        name: "4-Day Upper / Lower",
        daysPerWeek: 4,
        description: "Split your training between upper and lower body for intense hypertrophy focus.",
        days: [
            PlanDay(dayNumber: 1, title: "Upper Body", focusMuscles: "Chest, Back, Shoulders", icon: "arrow.up.circle.fill", color: "blue", exercises: [
                PlannedExercise(name: "Drop Push Up", sets: 3, reps: "10-12", restSeconds: 60),
                PlannedExercise(name: "Cable Pulldown Bicep Curl", sets: 3, reps: "10-12", restSeconds: 60),
                PlannedExercise(name: "Cable Seated Rear Lateral Raise", sets: 3, reps: "12-15", restSeconds: 60),
                PlannedExercise(name: "Dumbbell Incline Biceps Curl", sets: 3, reps: "10-12", restSeconds: 60),
                PlannedExercise(name: "Barbell Seated Overhead Triceps Extension", sets: 3, reps: "10-12", restSeconds: 60)
            ]),
            PlanDay(dayNumber: 2, title: "Lower Body", focusMuscles: "Quads, Hams, Abs", icon: "figure.walk", color: "green", exercises: [
                PlannedExercise(name: "Kettlebell Side Lunge", sets: 3, reps: "10-12", restSeconds: 90),
                PlannedExercise(name: "Dumbbell Lateral Lunge", sets: 3, reps: "10-12", restSeconds: 90),
                PlannedExercise(name: "Dumbbell Lateral Lunge", sets: 3, reps: "10-12", restSeconds: 60),
                PlannedExercise(name: "Twisted Leg Raise", sets: 3, reps: "15-20", restSeconds: 60)
            ]),
            PlanDay(dayNumber: 4, title: "Upper Body (Secondary)", focusMuscles: "Chest, Back, Arms", icon: "arrow.up.circle.fill", color: "purple", exercises: [
                PlannedExercise(name: "Incline Close Grip Push Up", sets: 3, reps: "10-12", restSeconds: 60),
                PlannedExercise(name: "Inverted Row With Straps", sets: 3, reps: "10-12", restSeconds: 60),
                PlannedExercise(name: "Cable Shoulder Press", sets: 3, reps: "10-12", restSeconds: 60),
                PlannedExercise(name: "Band Hammer Curl", sets: 3, reps: "12-15", restSeconds: 60)
            ]),
            PlanDay(dayNumber: 5, title: "Lower Body (Secondary)", focusMuscles: "Glutes, Quads, Abs", icon: "figure.walk", color: "pink", exercises: [
                PlannedExercise(name: "Kneeling Hip Thrust", sets: 3, reps: "12-15", restSeconds: 90),
                PlannedExercise(name: "Band Step Up", sets: 3, reps: "12-15", restSeconds: 60),
                PlannedExercise(name: "Weighted Russian Twist", sets: 3, reps: "20", restSeconds: 60)
            ])
        ]
    )
    
    static let performanceFiveDay = WorkoutPlan(
        name: "5-Day Performance",
        daysPerWeek: 5,
        description: "A high-frequency performance split covering push, pull, legs, and specific body focuses.",
        days: [
            PlanDay(dayNumber: 1, title: "Push", focusMuscles: "Chest, Shoulders", icon: "arrow.up.circle.fill", color: "blue", exercises: [
                PlannedExercise(name: "Spider Crawl Push Up", sets: 3, reps: "10-12", restSeconds: 60),
                PlannedExercise(name: "Dumbbell Lateral Raise", sets: 3, reps: "12-15", restSeconds: 60),
                PlannedExercise(name: "Cable Kneeling Triceps Extension", sets: 3, reps: "12-15", restSeconds: 60)
            ]),
            PlanDay(dayNumber: 2, title: "Pull", focusMuscles: "Back, Biceps, Abs", icon: "arrow.down.circle.fill", color: "purple", exercises: [
                PlannedExercise(name: "Inverted Row With Straps", sets: 3, reps: "10-12", restSeconds: 60),
                PlannedExercise(name: "Barbell Curl", sets: 3, reps: "10-12", restSeconds: 60),
                PlannedExercise(name: "Resistance Band Seated Hip Abduction", sets: 3, reps: "15-20", restSeconds: 60)
            ]),
            PlanDay(dayNumber: 3, title: "Legs", focusMuscles: "Quads, Hams", icon: "figure.walk", color: "green", exercises: [
                PlannedExercise(name: "Barbell Clean Deadlift", sets: 3, reps: "8-10", restSeconds: 120),
                PlannedExercise(name: "Barbell Box Squat", sets: 3, reps: "8-10", restSeconds: 120),
                PlannedExercise(name: "Smith Deadlift", sets: 3, reps: "10-12", restSeconds: 90)
            ]),
            PlanDay(dayNumber: 4, title: "Upper Body", focusMuscles: "Chest, Back", icon: "arrow.up.circle.fill", color: "amber", exercises: [
                PlannedExercise(name: "Modified Push Up to Forearms", sets: 3, reps: "10-12", restSeconds: 60),
                PlannedExercise(name: "L-Pull-Up", sets: 3, reps: "8-10", restSeconds: 90),
                PlannedExercise(name: "Band Lateral Raise", sets: 3, reps: "12-15", restSeconds: 60)
            ]),
            PlanDay(dayNumber: 5, title: "Lower Body", focusMuscles: "Legs, Abs", icon: "figure.walk", color: "pink", exercises: [
                PlannedExercise(name: "Dumbbell Single Leg Split Squat", sets: 3, reps: "10-12", restSeconds: 90),
                PlannedExercise(name: "Glute Bridge March", sets: 3, reps: "20", restSeconds: 60)
            ])
        ]
    )
    
    static let gluteFocused = WorkoutPlan(
        name: "Glute Focused",
        daysPerWeek: 4,
        description: "Specialized program targeting glute strength and hypertrophy.",
        days: [
            PlanDay(dayNumber: 1, title: "Foundation", focusMuscles: "Glutes", icon: "figure.walk", color: "pink", exercises: [
                PlannedExercise(name: "Barbell Sumo Romanian Deadlift", sets: 3, reps: "8-10", restSeconds: 90),
                PlannedExercise(name: "Kettlebell Romanian Deadlift", sets: 3, reps: "10-12", restSeconds: 60),
                PlannedExercise(name: "Suspended Split Squat", sets: 3, reps: "10-12", restSeconds: 60),
                PlannedExercise(name: "Cable Reverse Grip Pushdown", sets: 3, reps: "12", restSeconds: 60),
                PlannedExercise(name: "Back Lever", sets: 3, reps: "Hold", restSeconds: 60)
            ]),
            PlanDay(dayNumber: 2, title: "Volume", focusMuscles: "Glutes, Lower Body", icon: "figure.walk", color: "green", exercises: [
                PlannedExercise(name: "Cable Romanian Deadlift", sets: 3, reps: "12-15", restSeconds: 60),
                PlannedExercise(name: "Barbell Stiff Legged Deadlift", sets: 3, reps: "8-10", restSeconds: 90),
                PlannedExercise(name: "Weighted Squat", sets: 3, reps: "8-10", restSeconds: 90),
                PlannedExercise(name: "Kettlebell Two Arm Row", sets: 3, reps: "10-12", restSeconds: 60),
                PlannedExercise(name: "Wind Sprints", sets: 4, reps: "30s", restSeconds: 60)
            ]),
            PlanDay(dayNumber: 3, title: "Variety", focusMuscles: "Glutes, Shoulders", icon: "figure.walk", color: "purple", exercises: [
                PlannedExercise(name: "Smith Front Squat", sets: 3, reps: "8-12", restSeconds: 90),
                PlannedExercise(name: "Dumbbell Squat to Overhead Press", sets: 3, reps: "10-12", restSeconds: 60),
                PlannedExercise(name: "Barbell Curtsey Lunge", sets: 3, reps: "12", restSeconds: 60),
                PlannedExercise(name: "Dumbbell Seated Shoulder Press", sets: 3, reps: "10", restSeconds: 60),
                PlannedExercise(name: "Dumbbell Reverse Wrist Curl", sets: 3, reps: "15", restSeconds: 45)
            ]),
            PlanDay(dayNumber: 4, title: "Intensity", focusMuscles: "Glutes, Core", icon: "figure.walk", color: "blue", exercises: [
                PlannedExercise(name: "Smith Hack Squat", sets: 3, reps: "10-12", restSeconds: 90),
                PlannedExercise(name: "Barbell Walking Lunge", sets: 3, reps: "20 steps", restSeconds: 60),
                PlannedExercise(name: "Barbell Squat", sets: 3, reps: "6-8", restSeconds: 120),
                PlannedExercise(name: "Forearm Wall Slide", sets: 3, reps: "12", restSeconds: 45),
                PlannedExercise(name: "Iron Cross Plank", sets: 3, reps: "Hold", restSeconds: 60)
            ])
        ]
    )
    
    static let chestFocused = WorkoutPlan(
        name: "Chest Focused",
        daysPerWeek: 4,
        description: "Specialized program to build chest volume and upper body pressing power.",
        days: [
            PlanDay(dayNumber: 1, title: "Power", focusMuscles: "Chest, Cardio", icon: "arrow.up.circle.fill", color: "blue", exercises: [
                PlannedExercise(name: "Suspension Chest Press", sets: 3, reps: "10-12", restSeconds: 60),
                PlannedExercise(name: "Plyo Push Up", sets: 3, reps: "To Failure", restSeconds: 60),
                PlannedExercise(name: "Suspended Push Up", sets: 3, reps: "10-12", restSeconds: 60),
                PlannedExercise(name: "Standing Air Bike", sets: 3, reps: "1 min", restSeconds: 60),
                PlannedExercise(name: "Band Thruster", sets: 3, reps: "15", restSeconds: 60)
            ]),
            PlanDay(dayNumber: 2, title: "Concentration", focusMuscles: "Chest, Legs", icon: "arrow.up.circle.fill", color: "purple", exercises: [
                PlannedExercise(name: "Dumbbell Incline Rear Fly", sets: 3, reps: "12-15", restSeconds: 60),
                PlannedExercise(name: "Ez-bar Close Grip Bench Press", sets: 3, reps: "10-12", restSeconds: 90),
                PlannedExercise(name: "Barbell Reverse Grip Incline Bench Press", sets: 3, reps: "10-12", restSeconds: 90),
                PlannedExercise(name: "Barbell One Leg Squat", sets: 3, reps: "8-10", restSeconds: 90),
                PlannedExercise(name: "Leg Extension Plank", sets: 3, reps: "Hold", restSeconds: 60)
            ]),
            PlanDay(dayNumber: 3, title: "Isolation", focusMuscles: "Chest, Lower Back", icon: "arrow.up.circle.fill", color: "green", exercises: [
                PlannedExercise(name: "Scapula Dips", sets: 3, reps: "12-15", restSeconds: 60),
                PlannedExercise(name: "Barbell Floor Chest Press", sets: 3, reps: "8-10", restSeconds: 90),
                PlannedExercise(name: "Barbell Pullover to Press", sets: 3, reps: "10-12", restSeconds: 90),
                PlannedExercise(name: "Safety Bar Good Morning", sets: 3, reps: "10-12", restSeconds: 60),
                PlannedExercise(name: "Wrist Roller", sets: 3, reps: "2-3", restSeconds: 60)
            ]),
            PlanDay(dayNumber: 4, title: "Sculpt", focusMuscles: "Chest, Arms", icon: "arrow.up.circle.fill", color: "amber", exercises: [
                PlannedExercise(name: "Ring Reverse Fly", sets: 3, reps: "12-15", restSeconds: 60),
                PlannedExercise(name: "Cable Middle Fly", sets: 3, reps: "12-15", restSeconds: 60),
                PlannedExercise(name: "Cable Standing Fly", sets: 3, reps: "12-15", restSeconds: 60),
                PlannedExercise(name: "Finger Curls", sets: 3, reps: "20", restSeconds: 60),
                PlannedExercise(name: "Cable Bent Over Row", sets: 3, reps: "12", restSeconds: 60)
            ])
        ]
    )
/*
    static let pushPullSplitDaily = WorkoutPlan(
        name: "Push/Pull Split Daily",
        daysPerWeek: 4,
        description: "Specialized program to build chest volume and upper body pressing power.",
        days: [
            PlanDay(dayNumber: 1, title: "Push", focusMuscles: "Chest, Cardio", icon: "arrow.up.circle.fill", color: "blue", exercises: [
                PlannedExercise(name: "Barbell Bench Press", sets: 3, reps: "10-12", restSeconds: 60),
                PlannedExercise(name: "Dumbbell Seated Shoulder Press", sets: 3, reps: "10-12", restSeconds: 60),
                PlannedExercise(name: "Suspended Push Up", sets: 3, reps: "10-12", restSeconds: 60),
                PlannedExercise(name: "Triceps Pushdown With Rope", sets: 3, reps: "10-12", restSeconds: 60),
                PlannedExercise(name: "Dumbbell Incline Bench Press", sets: 3, reps: "10-12", restSeconds: 60)
            ]),
            PlanDay(dayNumber: 2, title: "Concentration", focusMuscles: "Chest, Legs", icon: "arrow.up.circle.fill", color: "purple", exercises: [
                PlannedExercise(name: "Dumbbell Incline Rear Fly", sets: 3, reps: "12-15", restSeconds: 60),
                PlannedExercise(name: "Ez-bar Close Grip Bench Press", sets: 3, reps: "10-12", restSeconds: 90),
                PlannedExercise(name: "Barbell Reverse Grip Incline Bench Press", sets: 3, reps: "10-12", restSeconds: 90),
                PlannedExercise(name: "Barbell One Leg Squat", sets: 3, reps: "8-10", restSeconds: 90),
                PlannedExercise(name: "Leg Extension Plank", sets: 3, reps: "Hold", restSeconds: 60)
            ]),
            PlanDay(dayNumber: 3, title: "Isolation", focusMuscles: "Chest, Lower Back", icon: "arrow.up.circle.fill", color: "green", exercises: [
                PlannedExercise(name: "Scapula Dips", sets: 3, reps: "12-15", restSeconds: 60),
                PlannedExercise(name: "Barbell Floor Chest Press", sets: 3, reps: "8-10", restSeconds: 90),
                PlannedExercise(name: "Barbell Pullover to Press", sets: 3, reps: "10-12", restSeconds: 90),
                PlannedExercise(name: "Safety Bar Good Morning", sets: 3, reps: "10-12", restSeconds: 60),
                PlannedExercise(name: "Wrist Roller", sets: 3, reps: "2-3", restSeconds: 60)
            ]),
            PlanDay(dayNumber: 4, title: "Sculpt", focusMuscles: "Chest, Arms", icon: "arrow.up.circle.fill", color: "amber", exercises: [
                PlannedExercise(name: "Ring Reverse Fly", sets: 3, reps: "12-15", restSeconds: 60),
                PlannedExercise(name: "Cable Middle Fly", sets: 3, reps: "12-15", restSeconds: 60),
                PlannedExercise(name: "Cable Standing Fly", sets: 3, reps: "12-15", restSeconds: 60),
                PlannedExercise(name: "Finger Curls", sets: 3, reps: "20", restSeconds: 60),
                PlannedExercise(name: "Cable Bent Over Row", sets: 3, reps: "12", restSeconds: 60)
            ])
        ]
    )
    */
    
    static let allPlans: [WorkoutPlan] = [
        threeDaySplit, fourDaySplit, fiveDaySplit,
        fullBodyThreeDay, upperLowerFourDay, performanceFiveDay,
        gluteFocused, chestFocused
    ]
}
