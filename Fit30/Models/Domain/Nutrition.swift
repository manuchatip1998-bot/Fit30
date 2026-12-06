//
//  Nutrition.swift
//  Fit30
//

import Foundation

enum MealType: String, Codable, CaseIterable, Identifiable, Comparable, Sendable {
    case breakfast, lunch, dinner, snack

    var id: String { rawValue }

    var displayName: String { rawValue.capitalized }

    var symbol: String {
        switch self {
        case .breakfast: "sunrise.fill"
        case .lunch: "sun.max.fill"
        case .dinner: "moon.stars.fill"
        case .snack: "carrot.fill"
        }
    }

    var sortOrder: Int {
        switch self {
        case .breakfast: 0
        case .lunch: 1
        case .snack: 2
        case .dinner: 3
        }
    }

    /// Default reminder time in minutes after midnight.
    var defaultReminderMinutes: Int {
        switch self {
        case .breakfast: 7 * 60 + 30
        case .lunch: 12 * 60 + 15
        case .snack: 16 * 60
        case .dinner: 19 * 60
        }
    }

    static func < (lhs: MealType, rhs: MealType) -> Bool { lhs.sortOrder < rhs.sortOrder }
}

enum IngredientUnit: String, Codable, Sendable {
    case g, ml, piece, tbsp, tsp, cup, slice, scoop, clove

    var display: String {
        switch self {
        case .g: "g"
        case .ml: "ml"
        case .piece: "pc"
        case .tbsp: "tbsp"
        case .tsp: "tsp"
        case .cup: "cup"
        case .slice: "slice"
        case .scoop: "scoop"
        case .clove: "clove"
        }
    }
}

enum GroceryCategory: String, Codable, CaseIterable, Identifiable, Comparable, Sendable {
    case protein, dairyEggs, produce, grains, pantry, spices, frozen, supplements

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .protein: "Meat & Seafood"
        case .dairyEggs: "Dairy & Eggs"
        case .produce: "Fruit & Vegetables"
        case .grains: "Grains & Bread"
        case .pantry: "Pantry"
        case .spices: "Herbs, Spices & Sauces"
        case .frozen: "Frozen"
        case .supplements: "Protein Powder"
        }
    }

    var symbol: String {
        switch self {
        case .protein: "fish.fill"
        case .dairyEggs: "carton.fill"
        case .produce: "leaf.fill"
        case .grains: "takeoutbag.and.cup.and.straw.fill"
        case .pantry: "cabinet.fill"
        case .spices: "flame.fill"
        case .frozen: "snowflake"
        case .supplements: "bolt.fill"
        }
    }

    static func < (lhs: GroceryCategory, rhs: GroceryCategory) -> Bool {
        (allCases.firstIndex(of: lhs) ?? 0) < (allCases.firstIndex(of: rhs) ?? 0)
    }
}

struct Ingredient: Codable, Hashable, Sendable {
    let name: String
    let quantity: Double
    let unit: IngredientUnit
    let category: GroceryCategory

    init(_ name: String, _ quantity: Double, _ unit: IngredientUnit, _ category: GroceryCategory) {
        self.name = name
        self.quantity = quantity
        self.unit = unit
        self.category = category
    }

    var displayQuantity: String {
        let number = quantity.truncatingRemainder(dividingBy: 1) == 0
            ? String(format: "%.0f", quantity)
            : String(format: "%.1f", quantity)
        return "\(number) \(unit.display)"
    }
}

struct MacroTotals: Hashable, Sendable {
    var protein: Double
    var carbs: Double
    var fat: Double

    static let zero = MacroTotals(protein: 0, carbs: 0, fat: 0)

    /// Atwater factors (4/4/9 kcal per gram).
    var calories: Int { Int((protein * 4 + carbs * 4 + fat * 9).rounded()) }

    static func + (lhs: MacroTotals, rhs: MacroTotals) -> MacroTotals {
        MacroTotals(protein: lhs.protein + rhs.protein, carbs: lhs.carbs + rhs.carbs, fat: lhs.fat + rhs.fat)
    }

    static func += (lhs: inout MacroTotals, rhs: MacroTotals) { lhs = lhs + rhs }
}

struct Meal: Identifiable, Codable, Hashable, Sendable {
    let id: String
    let name: String
    let type: MealType
    let summary: String
    let protein: Double
    let carbs: Double
    let fat: Double
    let cookingMinutes: Int
    let ingredients: [Ingredient]
    let instructions: [String]
    let tags: [String]
    let symbol: String

    init(
        id: String,
        name: String,
        type: MealType,
        summary: String,
        protein: Double,
        carbs: Double,
        fat: Double,
        cookingMinutes: Int,
        ingredients: [Ingredient],
        instructions: [String],
        tags: [String] = [],
        symbol: String = "fork.knife"
    ) {
        self.id = id
        self.name = name
        self.type = type
        self.summary = summary
        self.protein = protein
        self.carbs = carbs
        self.fat = fat
        self.cookingMinutes = cookingMinutes
        self.ingredients = ingredients
        self.instructions = instructions
        self.tags = tags
        self.symbol = symbol
    }

    var macros: MacroTotals { MacroTotals(protein: protein, carbs: carbs, fat: fat) }
    var calories: Int { macros.calories }
}

/// Daily nutrition target. Defaults follow the Fit30 brief:
/// 2200–2400 kcal · 170–190 g protein · 180–220 g carbs · 60–70 g fat.
struct NutritionTarget: Hashable, Sendable {
    var calories: ClosedRange<Int>
    var protein: ClosedRange<Double>
    var carbs: ClosedRange<Double>
    var fat: ClosedRange<Double>

    static let fit30 = NutritionTarget(
        calories: 2200...2400,
        protein: 170...190,
        carbs: 180...220,
        fat: 60...70
    )

    var calorieGoal: Int { (calories.lowerBound + calories.upperBound) / 2 }
    var proteinGoal: Int { Int((protein.lowerBound + protein.upperBound) / 2) }
    var carbsGoal: Int { Int((carbs.lowerBound + carbs.upperBound) / 2) }
    var fatGoal: Int { Int((fat.lowerBound + fat.upperBound) / 2) }
}

struct DailyMealPlan: Identifiable, Hashable, Sendable {
    let dayNumber: Int
    var breakfast: Meal
    var lunch: Meal
    var dinner: Meal
    var snack: Meal

    var id: Int { dayNumber }

    var meals: [Meal] { [breakfast, lunch, snack, dinner] }

    var totals: MacroTotals { meals.reduce(.zero) { $0 + $1.macros } }

    subscript(type: MealType) -> Meal {
        get {
            switch type {
            case .breakfast: breakfast
            case .lunch: lunch
            case .dinner: dinner
            case .snack: snack
            }
        }
        set {
            switch type {
            case .breakfast: breakfast = newValue
            case .lunch: lunch = newValue
            case .dinner: dinner = newValue
            case .snack: snack = newValue
            }
        }
    }

    func replacing(_ type: MealType, with meal: Meal) -> DailyMealPlan {
        var copy = self
        copy[type] = meal
        return copy
    }
}

struct ShoppingItem: Identifiable, Hashable, Sendable {
    let name: String
    let quantity: Double
    let unit: IngredientUnit
    let category: GroceryCategory
    let usedInMeals: Int

    var id: String { "\(category.rawValue)|\(name.lowercased())|\(unit.rawValue)" }

    var displayQuantity: String { Ingredient(name, quantity, unit, category).displayQuantity }
}

struct ShoppingSection: Identifiable, Hashable, Sendable {
    let category: GroceryCategory
    let items: [ShoppingItem]

    var id: GroceryCategory { category }
}
