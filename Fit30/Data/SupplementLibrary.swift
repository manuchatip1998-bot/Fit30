//
//  SupplementLibrary.swift
//  Fit30
//
//  Supplement information shown only after the G6PD warning is acknowledged.
//  General information — not medical advice.
//

import Foundation

enum SupplementLibrary {
    static let all: [Supplement] = [
        Supplement(
            id: "whey",
            name: "Whey Protein",
            purpose: "Convenient way to reach 170–190 g protein per day.",
            typicalDose: "1 scoop (25–30 g protein) when food falls short",
            g6pdRisk: .safe,
            notes: "Choose unflavoured or simply flavoured products without herbal 'fat-burning' blends.",
            symbol: "bolt.fill"
        ),
        Supplement(
            id: "creatine",
            name: "Creatine Monohydrate",
            purpose: "Supports strength and muscle retention during a calorie deficit.",
            typicalDose: "3–5 g per day with water",
            g6pdRisk: .safe,
            notes: "Well-studied. Drink enough water. Ask your doctor first if you have kidney concerns.",
            symbol: "atom"
        ),
        Supplement(
            id: "vitamin_d",
            name: "Vitamin D3",
            purpose: "Bone health and immunity, especially with little sun exposure.",
            typicalDose: "1,000–2,000 IU per day (test levels if possible)",
            g6pdRisk: .safe,
            notes: "Fat-soluble — take with a meal. Avoid megadoses without blood tests.",
            symbol: "sun.max.fill"
        ),
        Supplement(
            id: "omega3",
            name: "Omega-3 Fish Oil",
            purpose: "Heart health and joint comfort.",
            typicalDose: "1–2 g EPA+DHA per day",
            g6pdRisk: .safe,
            notes: "Check with your doctor if you take blood thinners.",
            symbol: "fish.fill"
        ),
        Supplement(
            id: "magnesium",
            name: "Magnesium Glycinate",
            purpose: "Muscle relaxation and sleep quality.",
            typicalDose: "200–400 mg elemental magnesium in the evening",
            g6pdRisk: .safe,
            notes: "Glycinate is gentle on the stomach.",
            symbol: "moon.zzz.fill"
        ),
        Supplement(
            id: "electrolytes",
            name: "Electrolytes (Sugar-Free)",
            purpose: "Hydration support on hot days and cardio sessions.",
            typicalDose: "1 serving in 500 ml water",
            g6pdRisk: .safe,
            notes: "Read the label — avoid products with high-dose vitamin C added.",
            symbol: "drop.fill"
        ),
        Supplement(
            id: "multivitamin",
            name: "Multivitamin",
            purpose: "Fills small gaps in a calorie-restricted diet.",
            typicalDose: "1 per day with food",
            g6pdRisk: .caution,
            notes: "Check the vitamin C content (keep well under 1,000 mg) and avoid synthetic vitamin K3 (menadione). Confirm with your pharmacist.",
            symbol: "pills.fill"
        ),
        Supplement(
            id: "alpha_lipoic_acid",
            name: "Alpha-Lipoic Acid",
            purpose: "Marketed for blood sugar and 'fat burning'.",
            typicalDose: "Not recommended by Fit30",
            g6pdRisk: .caution,
            notes: "An antioxidant with limited benefit for fat loss and case reports of problems in G6PD deficiency. Discuss with your doctor first.",
            symbol: "exclamationmark.triangle.fill"
        ),
        Supplement(
            id: "vitamin_c_high",
            name: "High-Dose Vitamin C (≥1,000 mg)",
            purpose: "Immune 'boosting' megadoses.",
            typicalDose: "Avoid",
            g6pdRisk: .avoid,
            notes: "High doses can trigger hemolysis in G6PD deficiency. Get vitamin C from fruit and vegetables instead.",
            symbol: "xmark.octagon.fill"
        ),
        Supplement(
            id: "chinese_herbal",
            name: "Chinese Herbal Medicines (e.g. Coptis / Huang Lian)",
            purpose: "Traditional remedies.",
            typicalDose: "Avoid",
            g6pdRisk: .avoid,
            notes: "Some herbs are known hemolysis triggers. Never take unlabelled herbal mixtures.",
            symbol: "xmark.octagon.fill"
        ),
        Supplement(
            id: "fat_burner",
            name: "Fat Burners / Herbal Weight-Loss Blends",
            purpose: "Marketed for fast fat loss.",
            typicalDose: "Avoid",
            g6pdRisk: .avoid,
            notes: "Proprietary blends hide ingredients and doses. Not needed — the 30-day plan works without them.",
            symbol: "xmark.octagon.fill"
        ),
        Supplement(
            id: "methylene_blue",
            name: "Methylene Blue",
            purpose: "Sold online as a 'nootropic'.",
            typicalDose: "Avoid",
            g6pdRisk: .avoid,
            notes: "Contraindicated in G6PD deficiency.",
            symbol: "xmark.octagon.fill"
        )
    ]
}
