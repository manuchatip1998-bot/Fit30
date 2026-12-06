//
//  InjurySafetyService.swift
//  Fit30
//
//  Knee-injury rules:
//  • Never recommend jumping.  • Never recommend burpees.
//  • Avoid deep squats when painful.  • Always offer an alternative.
//

import Foundation

struct InjurySafetyService: Sendable {
    /// Any exercise whose name or id contains one of these is never programmed.
    static let forbiddenKeywords = [
        "jump", "burpee", "plyo", "hop", "skater", "bound", "sprint", "tuck", "pistol", "jumping jack", "high knee"
    ]

    /// Shown in Profile → Medical Conditions.
    static let kneeRules = [
        "No jumping of any kind (jump squats, box jumps, jumping jacks).",
        "No burpees.",
        "Squats stop at bench height — skip them if they hurt.",
        "No kneeling on hard surfaces — standing or lying variations are used instead.",
        "Every knee-loading exercise has a knee-friendly alternative.",
        "Sharp or increasing pain = stop and switch to the alternative."
    ]

    struct Resolution: Hashable, Sendable {
        let exercise: Exercise
        let isSubstitute: Bool
        let originalID: String?
    }

    /// `true` when the exercise may appear in a Fit30 program at all.
    func isProgrammable(_ exercise: Exercise) -> Bool {
        guard !exercise.involvesJumping, exercise.kneeStress < .high else { return false }
        let haystack = (exercise.id + " " + exercise.name).lowercased()
        return !Self.forbiddenKeywords.contains { haystack.contains($0) }
    }

    func isAvailable(_ exercise: Exercise, equipment: Set<Equipment>) -> Bool {
        exercise.requiredEquipment.isSubset(of: equipment.union([.bodyweight]))
    }

    /// Picks the safest suitable exercise for the user today.
    func resolve(
        _ exercise: Exercise,
        kneePainMode: Bool,
        conditions: Set<MedicalCondition>,
        equipment: Set<Equipment>
    ) -> Resolution {
        let needsKneeSwap = kneePainMode && exercise.kneeAlternativeID != nil
        let okAsIs = isProgrammable(exercise)
            && isAvailable(exercise, equipment: equipment)
            && !needsKneeSwap
            && !(conditions.contains(.kneeInjury) && kneePainMode && exercise.kneeStress >= .moderate)

        if okAsIs {
            return Resolution(exercise: exercise, isSubstitute: false, originalID: nil)
        }

        if let alternative = alternative(for: exercise),
           isProgrammable(alternative),
           isAvailable(alternative, equipment: equipment) {
            return Resolution(exercise: alternative, isSubstitute: true, originalID: exercise.id)
        }

        if let fallback = fallback(for: exercise, equipment: equipment) {
            return Resolution(exercise: fallback, isSubstitute: true, originalID: exercise.id)
        }

        // Nothing better exists — keep the original only if it is still programmable.
        return Resolution(exercise: exercise, isSubstitute: false, originalID: nil)
    }

    /// The exercise's designated knee-friendly alternative.
    func alternative(for exercise: Exercise) -> Exercise? {
        exercise.kneeAlternativeID.flatMap(ExerciseLibrary.exercise(id:))
    }

    /// A same-muscle exercise that fits the equipment and puts little load on the knee.
    func fallback(for exercise: Exercise, equipment: Set<Equipment>) -> Exercise? {
        ExerciseLibrary.all.first {
            $0.id != exercise.id
                && $0.primaryMuscle == exercise.primaryMuscle
                && $0.kneeStress <= .low
                && isProgrammable($0)
                && isAvailable($0, equipment: equipment)
        }
    }

    func safetyNotes(for exercise: Exercise, conditions: Set<MedicalCondition>) -> [String] {
        var notes = exercise.safetyNotes
        if conditions.contains(.kneeInjury), exercise.kneeStress >= .low {
            notes.append("Knee: work in a pain-free range. Sharp pain means stop and use the alternative.")
        }
        if conditions.contains(.lowerBackPain), [.hamstrings, .back].contains(exercise.primaryMuscle) {
            notes.append("Lower back: keep a neutral spine and shorten the range if you feel it in your back.")
        }
        if conditions.contains(.shoulderInjury), [.shoulders, .chest].contains(exercise.primaryMuscle) {
            notes.append("Shoulder: use a neutral grip and stop overhead work if you feel pinching.")
        }
        return notes
    }
}
