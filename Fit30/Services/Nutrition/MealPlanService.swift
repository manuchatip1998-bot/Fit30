//
//  MealPlanService.swift
//  Fit30
//
//  Builds 30 distinct daily meal plans (breakfast, lunch, dinner, snack) that
//  land inside the nutrition target, avoid repeating yesterday's meals and
//  exclude anything unsafe for G6PD deficiency. Deterministic: the same
//  library always produces the same 30 days.
//

import Foundation

struct MealPlanService: Sendable {
    let library: [Meal]
    let target: NutritionTarget
    let safety: G6PDSafetyService
    private let plans: [DailyMealPlan]
    private let index: [String: Meal]

    init(
        library: [Meal] = MealLibrary.all,
        target: NutritionTarget = .fit30,
        safety: G6PDSafetyService = G6PDSafetyService(),
        days: Int = WorkoutProgramService.totalDays
    ) {
        let safeLibrary = library.filter(safety.isAllowed)
        self.library = safeLibrary
        self.target = target
        self.safety = safety
        self.index = Dictionary(safeLibrary.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        self.plans = Self.generate(library: safeLibrary, target: target, days: days)
    }

    // MARK: Queries

    var allPlans: [DailyMealPlan] { plans }

    func plan(forDay day: Int) -> DailyMealPlan? {
        guard !plans.isEmpty else { return nil }
        let clamped = min(max(day, 1), plans.count)
        return plans[clamped - 1]
    }

    func meal(id: String) -> Meal? { index[id] }

    func meals(of type: MealType) -> [Meal] {
        library.filter { $0.type == type }.sorted { $0.name < $1.name }
    }

    /// Same-type replacements, closest macros first.
    func alternatives(for meal: Meal, limit: Int = 12) -> [Meal] {
        library
            .filter { $0.type == meal.type && $0.id != meal.id }
            .sorted { distance($0, meal) < distance($1, meal) }
            .prefix(limit)
            .map { $0 }
    }

    /// `true` when a day's totals sit inside every target range.
    func isWithinTarget(_ totals: MacroTotals) -> Bool {
        target.calories.contains(totals.calories)
            && target.protein.contains(totals.protein)
            && target.carbs.contains(totals.carbs)
            && target.fat.contains(totals.fat)
    }

    private func distance(_ lhs: Meal, _ rhs: Meal) -> Double {
        abs(Double(lhs.calories - rhs.calories)) + abs(lhs.protein - rhs.protein) * 4
    }

    // MARK: Generation

    private static func generate(library: [Meal], target: NutritionTarget, days: Int) -> [DailyMealPlan] {
        let breakfasts = library.filter { $0.type == .breakfast }.sorted { $0.id < $1.id }
        let lunches = library.filter { $0.type == .lunch }.sorted { $0.id < $1.id }
        let dinners = library.filter { $0.type == .dinner }.sorted { $0.id < $1.id }
        let snacks = library.filter { $0.type == .snack }.sorted { $0.id < $1.id }
        guard !breakfasts.isEmpty, !lunches.isEmpty, !dinners.isEmpty, !snacks.isEmpty, days > 0 else { return [] }

        var generator = SplitMix64(seed: 0xF17_30)
        var usage: [String: Int] = [:]
        var usedCombos = Set<String>()
        var result: [DailyMealPlan] = []

        for day in 1...days {
            let previous = result.last
            var best: (score: Double, plan: DailyMealPlan)?

            for _ in 0..<800 {
                let plan = DailyMealPlan(
                    dayNumber: day,
                    breakfast: breakfasts[Int.random(in: 0..<breakfasts.count, using: &generator)],
                    lunch: lunches[Int.random(in: 0..<lunches.count, using: &generator)],
                    dinner: dinners[Int.random(in: 0..<dinners.count, using: &generator)],
                    snack: snacks[Int.random(in: 0..<snacks.count, using: &generator)]
                )
                let key = plan.meals.map(\.id).joined(separator: "|")
                if usedCombos.contains(key) { continue }
                if let previous,
                   previous.breakfast.id == plan.breakfast.id
                    || previous.lunch.id == plan.lunch.id
                    || previous.dinner.id == plan.dinner.id {
                    continue
                }
                // Lunch and dinner should not be the same dish type twice in one day.
                if plan.lunch.name == plan.dinner.name { continue }

                let macroScore = penalty(for: plan.totals, target: target) * 10
                let varietyScore = Double(plan.meals.reduce(0) { $0 + usage[$1.id, default: 0] }) * 0.35
                let score = macroScore + varietyScore
                if best == nil || score < best!.score {
                    best = (score, plan)
                }
            }

            let chosen = best?.plan ?? DailyMealPlan(
                dayNumber: day,
                breakfast: breakfasts[(day - 1) % breakfasts.count],
                lunch: lunches[(day - 1) % lunches.count],
                dinner: dinners[(day - 1) % dinners.count],
                snack: snacks[(day - 1) % snacks.count]
            )
            usedCombos.insert(chosen.meals.map(\.id).joined(separator: "|"))
            chosen.meals.forEach { usage[$0.id, default: 0] += 1 }
            result.append(chosen)
        }
        return result
    }

    /// 0 when inside every range; grows with relative distance outside, plus a
    /// small pull toward the centre of the calorie and protein targets.
    private static func penalty(for totals: MacroTotals, target: NutritionTarget) -> Double {
        func outside(_ value: Double, _ range: ClosedRange<Double>) -> Double {
            let width = max(range.upperBound - range.lowerBound, 1)
            if value < range.lowerBound { return (range.lowerBound - value) / width }
            if value > range.upperBound { return (value - range.upperBound) / width }
            return 0
        }
        let calorieRange = Double(target.calories.lowerBound)...Double(target.calories.upperBound)
        let out = outside(Double(totals.calories), calorieRange)
            + outside(totals.protein, target.protein)
            + outside(totals.carbs, target.carbs)
            + outside(totals.fat, target.fat)
        let centre = abs(Double(totals.calories - target.calorieGoal)) / 2000
            + abs(totals.protein - Double(target.proteinGoal)) / 400
        return out + centre
    }
}

/// Small deterministic PRNG so the generated plans never change between launches.
struct SplitMix64: RandomNumberGenerator, Sendable {
    private var state: UInt64

    init(seed: UInt64) { state = seed }

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}

enum ShoppingListBuilder {
    /// Aggregates every ingredient across the given plans, grouped by aisle.
    static func build(from plans: [DailyMealPlan]) -> [ShoppingSection] {
        build(from: plans.flatMap(\.meals))
    }

    static func build(from meals: [Meal]) -> [ShoppingSection] {
        struct Key: Hashable {
            let name: String
            let unit: IngredientUnit
            let category: GroceryCategory
        }
        var quantities: [Key: (displayName: String, quantity: Double, meals: Int)] = [:]
        for meal in meals {
            for ingredient in meal.ingredients {
                let key = Key(name: ingredient.name.lowercased(), unit: ingredient.unit, category: ingredient.category)
                let current = quantities[key] ?? (ingredient.name, 0, 0)
                quantities[key] = (current.displayName, current.quantity + ingredient.quantity, current.meals + 1)
            }
        }

        let items = quantities.map { key, value in
            ShoppingItem(name: value.displayName, quantity: value.quantity, unit: key.unit, category: key.category, usedInMeals: value.meals)
        }

        return Dictionary(grouping: items, by: \.category)
            .map { ShoppingSection(category: $0.key, items: $0.value.sorted { $0.name < $1.name }) }
            .sorted { $0.category < $1.category }
    }
}
