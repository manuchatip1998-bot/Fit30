//
//  BodyMath.swift
//  Fit30
//

import Foundation

/// Body composition formulas shared by the app.
enum BodyMath {
    static func bmi(weightKg: Double, heightCm: Double) -> Double {
        let meters = heightCm / 100
        guard meters > 0 else { return 0 }
        return weightKg / (meters * meters)
    }

    static func bmiCategory(_ bmi: Double) -> String {
        switch bmi {
        case ..<18.5: "Underweight"
        case 18.5..<25: "Healthy"
        case 25..<30: "Overweight"
        default: "Obese"
        }
    }

    /// U.S. Navy body-fat estimate (male formula when `gender` is not female).
    static func navyBodyFat(gender: Gender, heightCm: Double, waistCm: Double, neckCm: Double, hipCm: Double?) -> Double? {
        guard heightCm > 0, waistCm > neckCm else { return nil }
        let value: Double
        if gender == .female, let hipCm {
            value = 495 / (1.29579 - 0.35004 * log10(waistCm + hipCm - neckCm) + 0.22100 * log10(heightCm)) - 450
        } else {
            value = 495 / (1.0324 - 0.19077 * log10(waistCm - neckCm) + 0.15456 * log10(heightCm)) - 450
        }
        guard value.isFinite, value > 2, value < 70 else { return nil }
        return value
    }

    /// Mifflin–St Jeor basal metabolic rate.
    static func bmr(gender: Gender, weightKg: Double, heightCm: Double, age: Int) -> Double {
        let base = 10 * weightKg + 6.25 * heightCm - 5 * Double(age)
        return gender == .female ? base - 161 : base + 5
    }
}
