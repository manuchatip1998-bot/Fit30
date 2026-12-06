//
//  NutritionViewModel.swift
//  Fit30
//
//  Drives the Nutrition tab: the 30-day meal plan, eaten tracking,
//  meal replacement and favourites.
//

import Foundation
import Observation

enum NutritionRoute: Hashable {
    case meal(Meal, dayNumber: Int)
    case shopping(ClosedRange<Int>)
    case supplements
}

@MainActor
@Observable
final class NutritionViewModel {
    @ObservationIgnored private let container: AppContainer
    @ObservationIgnored private var hasLoaded = false

    var selectedDay: Int = 1
    /// Meal whose replacement sheet is open.
    var replacingMeal: Meal?

    private(set) var plan: DailyMealPlan?
    private(set) var plannedMealIDs: [MealType: String] = [:]
    private(set) var logs: [MealType: MealLog] = [:]
    private(set) var favorites: Set<String> = []
    private(set) var calorieTarget = 2300
    private(set) var proteinTarget = 180
    private(set) var carbsTarget = 200
    private(set) var fatTarget = 65
    private(set) var hasG6PD = true
    private(set) var todayDayNumber = 1

    init(container: AppContainer) {
        self.container = container
    }

    // MARK: Loading

    func load() {
        if !hasLoaded {
            hasLoaded = true
            selectedDay = container.todayDayNumber
        }
        reload()
    }

    func reload() {
        let profile = container.profile
        calorieTarget = profile.effectiveCalorieTarget
        proteinTarget = profile.proteinTarget
        carbsTarget = profile.carbsTarget
        fatTarget = profile.fatTarget
        hasG6PD = profile.hasG6PD
        todayDayNumber = container.todayDayNumber

        plan = container.mealPlan(forDay: selectedDay)
        if let planned = container.mealPlanService.plan(forDay: selectedDay) {
            plannedMealIDs = Dictionary(uniqueKeysWithValues: MealType.allCases.map { ($0, planned[$0].id) })
        } else {
            plannedMealIDs = [:]
        }
        logs = Dictionary(
            container.mealRepository.logs(on: date).map { ($0.mealType, $0) },
            uniquingKeysWith: { first, _ in first }
        )
        favorites = container.mealRepository.favoriteMealIDs()
    }

    func select(day: Int) {
        let clamped = min(max(day, 1), WorkoutProgramService.totalDays)
        guard clamped != selectedDay else { return }
        selectedDay = clamped
        reload()
    }

    // MARK: Derived

    var date: Date { container.date(forDay: selectedDay) }

    var isToday: Bool { selectedDay == todayDayNumber && Calendar.current.isDateInToday(date) }

    func date(forDay day: Int) -> Date { container.date(forDay: day) }

    var orderedMeals: [Meal] { plan?.meals ?? [] }

    var plannedTotals: MacroTotals { plan?.totals ?? .zero }

    var eatenLogs: [MealLog] { logs.values.filter(\.isEaten) }

    var eatenCount: Int { eatenLogs.count }

    var eatenTotals: MacroTotals {
        eatenLogs.reduce(.zero) { $0 + MacroTotals(protein: $1.protein, carbs: $1.carbs, fat: $1.fat) }
    }

    var caloriesEaten: Int { eatenLogs.reduce(0) { $0 + $1.calories } }

    var caloriesRemaining: Int { max(calorieTarget - caloriesEaten, 0) }

    var calorieProgress: Double {
        calorieTarget > 0 ? Double(caloriesEaten) / Double(calorieTarget) : 0
    }

    func isEaten(_ type: MealType) -> Bool { logs[type]?.isEaten ?? false }

    func isSwapped(_ type: MealType) -> Bool {
        guard let current = plan?[type].id, let planned = plannedMealIDs[type] else { return false }
        return current != planned
    }

    func isFavorite(_ meal: Meal) -> Bool { favorites.contains(meal.id) }

    /// Week (Mon–Sun program block) containing the selected day, clamped to 1…30.
    var weekRange: ClosedRange<Int> {
        let start = ((selectedDay - 1) / 7) * 7 + 1
        return start...min(start + 6, WorkoutProgramService.totalDays)
    }

    // MARK: Actions

    func toggleEaten(_ meal: Meal) {
        let newValue = !isEaten(meal.type)
        let planned = plannedMealIDs[meal.type] ?? meal.id
        container.mealRepository.setEaten(newValue, meal: meal, plannedMealID: planned, dayNumber: selectedDay, date: date)

        if newValue, container.profile.healthKitEnabled {
            let health = container.health
            let when = isToday ? Date.now : Date.at(minutes: meal.type.defaultReminderMinutes, on: date)
            Task { try? await health.saveMeal(calories: meal.calories, protein: meal.protein, carbs: meal.carbs, fat: meal.fat, date: when) }
        }
        if newValue { container.haptics.play(.success) }
        container.notifyDataChanged()
        container.evaluateProgress()
        reload()
    }

    func replace(type: MealType, with meal: Meal) {
        let planned = plannedMealIDs[type] ?? meal.id
        if meal.id == planned {
            container.mealRepository.resetSwap(type: type, date: date)
        } else {
            container.mealRepository.swap(to: meal, plannedMealID: planned, dayNumber: selectedDay, date: date)
        }
        container.haptics.play(.medium)
        container.notifyDataChanged()
        reload()
    }

    func resetToPlan(_ type: MealType) {
        container.mealRepository.resetSwap(type: type, date: date)
        container.notifyDataChanged()
        reload()
    }

    func toggleFavorite(_ meal: Meal) {
        _ = container.mealRepository.toggleFavorite(mealID: meal.id)
        container.haptics.play(.selection)
        favorites = container.mealRepository.favoriteMealIDs()
    }
}
