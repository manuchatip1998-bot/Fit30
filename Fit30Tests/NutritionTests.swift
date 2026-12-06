//
//  NutritionTests.swift
//  Fit30Tests
//

import Foundation
import Testing
@testable import Fit30

@Suite("Meal plans & G6PD safety")
struct NutritionTests {
    let service = MealPlanService()
    let safety = G6PDSafetyService()

    @Test("30 different daily plans")
    func thirtyPlans() {
        #expect(service.allPlans.count == 30)
        let combos = Set(service.allPlans.map { $0.meals.map(\.id).joined(separator: "|") })
        #expect(combos.count == 30)
    }

    @Test("Every day hits 2200–2400 kcal, 170–190 P, 180–220 C, 60–70 F")
    func macrosInRange() {
        for plan in service.allPlans {
            let totals = plan.totals
            #expect(service.isWithinTarget(totals), "Day \(plan.dayNumber): \(totals.calories) kcal P\(Int(totals.protein)) C\(Int(totals.carbs)) F\(Int(totals.fat))")
        }
    }

    @Test("Lunch and dinner never repeat on consecutive days")
    func variety() {
        for (today, tomorrow) in zip(service.allPlans, service.allPlans.dropFirst()) {
            #expect(today.lunch.id != tomorrow.lunch.id)
            #expect(today.dinner.id != tomorrow.dinner.id)
        }
    }

    @Test("No meal contains fava beans or G6PD caution ingredients")
    func g6pdSafeMeals() {
        for meal in MealLibrary.all {
            #expect(safety.risk(for: meal) == .safe, "\(meal.id)")
        }
    }

    @Test("Fava beans are always flagged", arguments: ["Fava beans", "broad bean salad", "ถั่วปากอ้า", "Tonic water"])
    func favaFlagged(name: String) {
        #expect(safety.risk(forIngredient: name) == .avoid)
    }

    @Test("A meal with fava beans is excluded from plans")
    func unsafeMealExcluded() {
        let unsafe = Meal(
            id: "x_fava",
            name: "Fava Bean Stew",
            type: .lunch,
            summary: "",
            protein: 55, carbs: 65, fat: 20,
            cookingMinutes: 10,
            ingredients: [Ingredient("Fava beans", 200, .g, .pantry)],
            instructions: ["a", "b", "c"]
        )
        let custom = MealPlanService(library: MealLibrary.all + [unsafe])
        #expect(custom.meal(id: "x_fava") == nil)
        #expect(!custom.allPlans.contains { $0.lunch.id == "x_fava" })
    }

    @Test("Unsafe supplements are never recommendable")
    func supplements() {
        let recommendable = safety.recommendable(SupplementLibrary.all)
        #expect(recommendable.allSatisfy { $0.g6pdRisk != .avoid })
        #expect(SupplementLibrary.all.contains { $0.id == "vitamin_c_high" && $0.g6pdRisk == .avoid })
    }

    @Test("Alternatives share the meal type")
    func alternatives() throws {
        let plan = try #require(service.plan(forDay: 1))
        for type in MealType.allCases {
            let alternatives = service.alternatives(for: plan[type])
            #expect(!alternatives.isEmpty)
            #expect(alternatives.allSatisfy { $0.type == type && $0.id != plan[type].id })
        }
    }

    @Test("Shopping list aggregates a week of ingredients")
    func shoppingList() {
        let sections = ShoppingListBuilder.build(from: Array(service.allPlans.prefix(7)))
        #expect(!sections.isEmpty)
        #expect(sections.allSatisfy { !$0.items.isEmpty })
        #expect(sections.map(\.category) == sections.map(\.category).sorted())
    }
}
