//
//  MealLibrary.swift
//  Fit30
//
//  Recipe catalogue. Recipes live in MealLibrary+Breakfast/Lunch/Dinner/Snack.
//  Every recipe is G6PD-safe (no fava/broad beans, no legumes flagged for
//  caution) and macros are per single serving.
//
//  Per-meal macro guide used to keep any daily combination inside the target
//  (2200–2400 kcal · 170–190 P · 180–220 C · 60–70 F):
//    Breakfast ≈ 42 P · 55 C · 17 F
//    Lunch     ≈ 55 P · 65 C · 20 F
//    Dinner    ≈ 52 P · 55 C · 20 F
//    Snack     ≈ 35 P · 40 C · 11 F
//

import Foundation

enum MealLibrary {
    static let all: [Meal] = breakfasts + lunches + dinners + snacks

    private static let index: [String: Meal] = Dictionary(uniqueKeysWithValues: all.map { ($0.id, $0) })

    static func meal(id: String) -> Meal? { index[id] }

    static func meals(of type: MealType) -> [Meal] {
        all.filter { $0.type == type }
    }
}
