//
//  G6PDSafetyService.swift
//  Fit30
//
//  G6PD deficiency rules:
//  • Never recommend fava (broad) beans.
//  • Never recommend unsafe supplements.
//  • Always show a warning before supplement information.
//
//  This is general information, not medical advice.
//

import Foundation

struct G6PDSafetyService: Sendable {
    /// Ingredients that are never used in Fit30 meal plans.
    static let forbiddenFoodKeywords = [
        "fava", "broad bean", "ful medames", "ถั่วปากอ้า", "tonic water", "quinine"
    ]

    /// Foods some G6PD guidance lists for caution. Fit30's plans avoid them,
    /// and they are flagged if they appear in a meal.
    static let cautionFoodKeywords = [
        "tofu", "soy milk", "soybean", "edamame", "chickpea", "lentil", "peanut", "bitter melon", "bitter gourd", "menthol"
    ]

    static let warningTitle = "G6PD Safety Check"

    static let warningMessage = """
    You have G6PD deficiency. Some supplements, herbal products and medicines can trigger \
    hemolysis (breakdown of red blood cells) — for example high-dose vitamin C, certain \
    Chinese herbal medicines and methylene blue. Fava beans must be avoided.

    Always check with your doctor or pharmacist before starting any supplement. \
    Fit30 provides general information only and is not a substitute for medical advice.
    """

    /// Commonly cited triggers to discuss with a doctor (shown in the safety screen).
    static let commonTriggers = [
        "Fava (broad) beans and products made from them",
        "High-dose vitamin C supplements (over ~1,000 mg/day)",
        "Some Chinese herbal medicines (e.g. Coptis / Huang Lian)",
        "Methylene blue",
        "Naphthalene (mothballs)",
        "Henna applied to the skin (especially in children)",
        "Certain medicines — e.g. primaquine, dapsone, rasburicase, nitrofurantoin and some sulfonamides"
    ]

    static let hemolysisSymptoms = [
        "Dark (tea- or cola-coloured) urine",
        "Yellowing of the skin or eyes",
        "Sudden fatigue, shortness of breath or racing heart",
        "Back or abdominal pain after a new food, supplement or medicine"
    ]

    func risk(forIngredient name: String) -> G6PDRisk {
        let text = name.lowercased()
        if Self.forbiddenFoodKeywords.contains(where: { text.contains($0) }) { return .avoid }
        if Self.cautionFoodKeywords.contains(where: { text.contains($0) }) { return .caution }
        return .safe
    }

    func risk(for meal: Meal) -> G6PDRisk {
        let texts = [meal.name] + meal.ingredients.map(\.name)
        return texts.map(risk(forIngredient:)).max() ?? .safe
    }

    func isAllowed(_ meal: Meal) -> Bool { risk(for: meal) != .avoid }

    func flaggedIngredients(in meal: Meal) -> [(ingredient: Ingredient, risk: G6PDRisk)] {
        meal.ingredients.compactMap { ingredient in
            let risk = risk(forIngredient: ingredient.name)
            return risk == .safe ? nil : (ingredient, risk)
        }
    }

    /// Supplements Fit30 will show as options (never `.avoid`).
    func recommendable(_ supplements: [Supplement]) -> [Supplement] {
        supplements.filter { $0.g6pdRisk != .avoid }
    }
}
