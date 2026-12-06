//
//  Exercise.swift
//  Fit30
//

import Foundation

/// A recommended dumbbell load, e.g. 12–15 kg each hand.
struct WeightRange: Codable, Hashable, Sendable {
    var minKg: Double
    var maxKg: Double
    /// `true` = one dumbbell in each hand, `false` = a single dumbbell.
    var perHand: Bool

    init(_ minKg: Double, _ maxKg: Double, perHand: Bool = true) {
        self.minKg = minKg
        self.maxKg = maxKg
        self.perHand = perHand
    }

    func adding(_ kg: Double) -> WeightRange {
        WeightRange(minKg + kg, maxKg + kg, perHand: perHand)
    }

    /// Midpoint rounded to the nearest 0.5 kg — the default working weight.
    var suggestedKg: Double { ((minKg + maxKg) / 2 * 2).rounded() / 2 }

    var displayText: String {
        let range = minKg == maxKg
            ? WeightRange.format(minKg)
            : "\(WeightRange.format(minKg))–\(WeightRange.format(maxKg))"
        return "\(range) kg \(perHand ? "each hand" : "(one dumbbell)")"
    }

    static func format(_ kg: Double) -> String {
        kg.truncatingRemainder(dividingBy: 1) == 0
            ? String(format: "%.0f", kg)
            : String(format: "%.1f", kg)
    }
}

struct Exercise: Identifiable, Hashable, Codable, Sendable {
    let id: String
    let name: String
    let primaryMuscle: MuscleGroup
    let secondaryMuscles: [MuscleGroup]
    let kind: ExerciseKind
    let equipment: [Equipment]
    let difficulty: Difficulty
    let kneeStress: KneeStress
    /// Must be `false` for every exercise Fit30 programs (knee injury rule).
    let involvesJumping: Bool
    /// Performed one side at a time (reps are "each side").
    let isUnilateral: Bool
    /// Starting load for week 1. `nil` for bodyweight / timed work.
    let baseWeight: WeightRange?
    /// Load added every two weeks (2.5 kg for compounds, smaller for isolation work).
    let weightIncrementKg: Double
    /// Metabolic equivalent used to estimate calories.
    let met: Double
    /// SF Symbol used by the animation placeholder.
    let symbol: String
    let instructions: [String]
    let tips: [String]
    let commonMistakes: [String]
    let safetyNotes: [String]
    /// Exercise to use instead when the knee hurts. `nil` = already knee-safe.
    let kneeAlternativeID: String?

    init(
        id: String,
        name: String,
        primaryMuscle: MuscleGroup,
        secondaryMuscles: [MuscleGroup] = [],
        kind: ExerciseKind = .strength,
        equipment: [Equipment],
        difficulty: Difficulty = .beginner,
        kneeStress: KneeStress = .none,
        involvesJumping: Bool = false,
        isUnilateral: Bool = false,
        baseWeight: WeightRange? = nil,
        weightIncrementKg: Double = 2.5,
        met: Double = 5.0,
        symbol: String = "figure.strengthtraining.traditional",
        instructions: [String],
        tips: [String] = [],
        commonMistakes: [String] = [],
        safetyNotes: [String] = [],
        kneeAlternativeID: String? = nil
    ) {
        self.id = id
        self.name = name
        self.primaryMuscle = primaryMuscle
        self.secondaryMuscles = secondaryMuscles
        self.kind = kind
        self.equipment = equipment
        self.difficulty = difficulty
        self.kneeStress = kneeStress
        self.involvesJumping = involvesJumping
        self.isUnilateral = isUnilateral
        self.baseWeight = baseWeight
        self.weightIncrementKg = weightIncrementKg
        self.met = met
        self.symbol = symbol
        self.instructions = instructions
        self.tips = tips
        self.commonMistakes = commonMistakes
        self.safetyNotes = safetyNotes
        self.kneeAlternativeID = kneeAlternativeID
    }

    var usesDumbbells: Bool { equipment.contains(.dumbbells) && baseWeight != nil }

    var muscleSummary: String {
        ([primaryMuscle] + secondaryMuscles).map(\.displayName).joined(separator: " · ")
    }

    /// All equipment except bodyweight (which is always available).
    var requiredEquipment: Set<Equipment> { Set(equipment).subtracting([.bodyweight]) }
}
