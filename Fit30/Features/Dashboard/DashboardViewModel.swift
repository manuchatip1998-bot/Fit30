//
//  DashboardViewModel.swift
//  Fit30
//

import Foundation
import Observation

@MainActor
@Observable
final class DashboardViewModel {
    private let container: AppContainer

    // Profile
    private(set) var name = ""
    private(set) var currentWeightKg: Double = 0
    private(set) var goalWeightKg: Double = 0
    private(set) var startWeightKg: Double = 0
    private(set) var weightGoalProgress: Double = 0

    // Program
    private(set) var dayNumber = 1
    private(set) var isProgramActive = true
    private(set) var workout: WorkoutDay?
    private(set) var exercisesCompleted = 0
    private(set) var workoutCompleted = false
    private(set) var programCompletion: Double = 0
    private(set) var streak = 0

    // Nutrition
    private(set) var mealPlan: DailyMealPlan?
    private(set) var eatenMealTypes: Set<MealType> = []
    private(set) var calorieTarget = 0
    private(set) var proteinTarget = 0

    // Daily
    private(set) var metrics = DailyMetrics()
    private(set) var score = DailyScore.empty
    private(set) var lastSleep: SleepEntry?
    private(set) var quote = QuoteLibrary.quote()
    private(set) var level = LevelSystem.level(forXP: 0)
    private(set) var topRecommendation: Recommendation?

    init(container: AppContainer) {
        self.container = container
    }

    func load() {
        let profile = container.profile
        name = profile.name
        currentWeightKg = profile.currentWeightKg
        goalWeightKg = profile.goalWeightKg
        startWeightKg = profile.startWeightKg
        weightGoalProgress = profile.weightGoalProgress
        calorieTarget = profile.effectiveCalorieTarget
        proteinTarget = profile.proteinTarget

        dayNumber = container.todayDayNumber
        isProgramActive = container.isProgramActive
        let day = container.workoutDay(dayNumber)
        workout = day
        let log = container.workoutRepository.log(forDay: dayNumber)
        exercisesCompleted = log?.completedExerciseCount ?? 0
        workoutCompleted = log?.isCompleted ?? false

        let completedDays = container.workoutRepository.allLogs().filter(\.isCompleted).count
        programCompletion = min(Double(completedDays) / Double(WorkoutProgramService.totalDays), 1)
        streak = container.currentStreak

        mealPlan = container.mealPlan(forDay: dayNumber)
        eatenMealTypes = Set(container.mealRepository.logs(on: .now).filter(\.isEaten).map(\.mealType))

        metrics = container.dailyMetrics(for: .now)
        score = DailyScoreCalculator.score(metrics)
        lastSleep = container.sleepRepository.entry(forWakeDay: .now)
        quote = QuoteLibrary.quote()
        level = container.levelInfo()
        topRecommendation = container.recommendations().first
    }

    // MARK: Derived

    var greeting: String {
        let hour = Calendar.current.component(.hour, from: .now)
        let part: String
        switch hour {
        case 5..<12: part = "Good morning"
        case 12..<17: part = "Good afternoon"
        default: part = "Good evening"
        }
        return "\(part), \(name)"
    }

    var caloriesRemaining: Int { max(calorieTarget - metrics.caloriesConsumed, 0) }
    var proteinRemaining: Int { max(proteinTarget - Int(metrics.proteinConsumed), 0) }

    var exerciseTotal: Int { workout?.exercises.count ?? 0 }

    var workoutProgress: Double {
        workoutCompleted ? 1 : (exerciseTotal == 0 ? 0 : Double(exercisesCompleted) / Double(exerciseTotal))
    }

    var waterProgress: Double {
        metrics.waterGoalMl == 0 ? 0 : Double(metrics.waterMl) / Double(metrics.waterGoalMl)
    }

    var sleepProgress: Double {
        guard let hours = metrics.sleepHours else { return 0 }
        return hours / max(metrics.sleepGoalHours, 1)
    }

    var calorieProgress: Double {
        calorieTarget == 0 ? 0 : Double(metrics.caloriesConsumed) / Double(calorieTarget)
    }

    var rings: [RingData] {
        [
            RingData(id: "workout", title: "Workout", progress: workoutProgress, color: Fit30Palette.workout, symbol: "flame.fill",
                     valueText: workoutCompleted ? "Done" : "\(exercisesCompleted)/\(exerciseTotal)"),
            RingData(id: "calories", title: "Calories", progress: calorieProgress, color: Fit30Palette.calories, symbol: "fork.knife",
                     valueText: "\(metrics.caloriesConsumed.formatted()) kcal"),
            RingData(id: "water", title: "Water", progress: waterProgress, color: Fit30Palette.water, symbol: "drop.fill",
                     valueText: Double(metrics.waterMl).litersText),
            RingData(id: "sleep", title: "Sleep", progress: sleepProgress, color: Fit30Palette.sleep, symbol: "moon.zzz.fill",
                     valueText: metrics.sleepHours.map { "\($0.formatted(decimals: 1)) h" } ?? "—")
        ]
    }

    // MARK: Actions

    func addWater(_ amount: Int) {
        container.addWater(amount)
        load()
    }

    func toggleMeal(_ type: MealType) {
        guard let meal = mealPlan?[type] else { return }
        let planned = container.mealPlanService.plan(forDay: dayNumber)?[type].id ?? meal.id
        let eaten = !eatenMealTypes.contains(type)
        container.mealRepository.setEaten(eaten, meal: meal, plannedMealID: planned, dayNumber: dayNumber, date: .now)
        if eaten, container.profile.healthKitEnabled {
            let health = container.health
            Task { try? await health.saveMeal(calories: meal.calories, protein: meal.protein, carbs: meal.carbs, fat: meal.fat, date: .now) }
        }
        container.notifyDataChanged()
        container.evaluateProgress()
        load()
    }

    func openWorkout() {
        container.dashboardPath.append(.workoutDay(dayNumber))
    }

    func openNutrition() {
        container.selectedTab = .nutrition
    }
}
