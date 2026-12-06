//
//  ProgressiveOverloadEngine.swift
//  Fit30
//
//  Week 1: 4×10 · Week 2: 4×12 · Week 3: +2.5 kg 4×10 · Week 4: 4×12 · …
//  plus personal "increase the dumbbell" advice from logged sessions.
//

import Foundation

struct WeightAdvice: Hashable, Sendable {
    enum Direction: String, Sendable {
        case increase, hold, decrease

        var symbol: String {
            switch self {
            case .increase: "arrow.up.circle.fill"
            case .hold: "equal.circle.fill"
            case .decrease: "arrow.down.circle.fill"
            }
        }
    }

    let direction: Direction
    let suggestedKg: Double
    let reason: String
}

enum ProgressiveOverloadEngine {
    struct Resolved: Hashable, Sendable {
        let sets: Int
        let reps: Int?
        let seconds: Int?
        let minutes: Int?
        let weight: WeightRange?
        let step: OverloadStep
    }

    /// Applies the week's overload to a template.
    static func resolve(_ template: ExerciseTemplate, exercise: Exercise, week rawWeek: Int) -> Resolved {
        let week = max(rawWeek, 1)
        switch template.progression {
        case .dumbbell(let repStep):
            let isVolumeWeek = week.isMultiple(of: 2)
            let loadCycles = (week - 1) / 2
            let addedReps = isVolumeWeek ? repStep : 0
            let increment = Double(loadCycles) * exercise.weightIncrementKg
            let weight = exercise.baseWeight?.adding(increment)
            let reps = (template.reps ?? 10) + addedReps
            let summary: String
            if week == 1 {
                summary = "Baseline · \(template.sets)×\(reps)"
            } else if isVolumeWeek {
                summary = increment > 0
                    ? "+\(repStep) reps at +\(WeightRange.format(increment)) kg · \(template.sets)×\(reps)"
                    : "+\(repStep) reps, same weight · \(template.sets)×\(reps)"
            } else {
                summary = "+\(WeightRange.format(increment)) kg vs week 1 · \(template.sets)×\(reps)"
            }
            return Resolved(
                sets: template.sets,
                reps: reps,
                seconds: nil,
                minutes: nil,
                weight: weight,
                step: OverloadStep(week: week, weightIncrementKg: increment, addedReps: addedReps, addedSeconds: 0, addedMinutes: 0, summary: summary)
            )

        case .reps(let step):
            let added = (week - 1) * step
            let reps = (template.reps ?? 8) + added
            return Resolved(
                sets: template.sets,
                reps: reps,
                seconds: nil,
                minutes: nil,
                weight: exercise.baseWeight,
                step: OverloadStep(week: week, weightIncrementKg: 0, addedReps: added, addedSeconds: 0, addedMinutes: 0,
                                   summary: added == 0 ? "Baseline · \(template.sets)×\(reps)" : "+\(added) reps vs week 1 · \(template.sets)×\(reps)")
            )

        case .time(let stepSeconds):
            let added = (week - 1) * stepSeconds
            let seconds = (template.seconds ?? 30) + added
            let weight = exercise.baseWeight?.adding(Double((week - 1) / 2) * exercise.weightIncrementKg)
            return Resolved(
                sets: template.sets,
                reps: nil,
                seconds: seconds,
                minutes: nil,
                weight: weight,
                step: OverloadStep(week: week, weightIncrementKg: 0, addedReps: 0, addedSeconds: added, addedMinutes: 0,
                                   summary: added == 0 ? "Baseline · \(template.sets)×\(seconds)s" : "+\(added)s per set · \(template.sets)×\(seconds)s")
            )

        case .duration(let stepMinutes):
            let added = (week - 1) * stepMinutes
            let minutes = (template.minutes ?? 30) + added
            return Resolved(
                sets: 1,
                reps: nil,
                seconds: nil,
                minutes: minutes,
                weight: nil,
                step: OverloadStep(week: week, weightIncrementKg: 0, addedReps: 0, addedSeconds: 0, addedMinutes: added,
                                   summary: added == 0 ? "\(minutes) min steady pace" : "+\(added) min vs week 1 · \(minutes) min")
            )

        case .maintain:
            return Resolved(
                sets: template.sets,
                reps: template.reps,
                seconds: template.seconds,
                minutes: template.minutes,
                weight: exercise.baseWeight,
                step: OverloadStep(week: week, weightIncrementKg: 0, addedReps: 0, addedSeconds: 0, addedMinutes: 0, summary: "Recovery — keep it easy")
            )
        }
    }

    /// Plain-language description of a program week.
    static func weekSummary(for week: Int) -> String {
        switch week {
        case ...1: "Week 1 · Foundation — 4×10, learn every movement"
        case 2: "Week 2 · Volume — 4×12 with the same dumbbells"
        case 3: "Week 3 · Load — +2.5 kg, back to 4×10"
        case 4: "Week 4 · Volume — 4×12 at the heavier weight"
        default:
            week.isMultiple(of: 2)
                ? "Week \(week) · Volume — add reps at the current weight"
                : "Week \(week) · Load — +2.5 kg again, 4×10"
        }
    }

    /// Personal advice based on what the user actually lifted and how it felt.
    /// "If the workout becomes easy → increase the dumbbell."
    static func advice(for exercise: Exercise, history: [ExercisePerformance]) -> WeightAdvice? {
        guard exercise.usesDumbbells else { return nil }
        let sessions = history
            .filter { $0.exerciseID == exercise.id }
            .sorted { $0.date > $1.date }
        guard let last = sessions.first, let lastWeight = last.weightKg, lastWeight > 0 else { return nil }
        let increment = exercise.weightIncrementKg

        if last.feel == .pain {
            return WeightAdvice(
                direction: .decrease,
                suggestedKg: max(lastWeight - increment, increment),
                reason: "You reported pain last time. Drop the load and use the knee-friendly alternative if it returns."
            )
        }

        let lastTwoEasy = sessions.prefix(2).count == 2 && sessions.prefix(2).allSatisfy { $0.feel == .easy }
        if (last.feel == .easy && last.completedAllTargetReps) || lastTwoEasy {
            return WeightAdvice(
                direction: .increase,
                suggestedKg: lastWeight + increment,
                reason: "\(WeightRange.format(lastWeight)) kg felt easy and you hit every rep — increase the dumbbell by \(WeightRange.format(increment)) kg."
            )
        }

        if last.feel == .hard && !last.completedAllTargetReps {
            return WeightAdvice(
                direction: .hold,
                suggestedKg: lastWeight,
                reason: "Stay at \(WeightRange.format(lastWeight)) kg until you complete every rep with good form."
            )
        }

        return nil
    }
}

enum CalorieEstimator {
    /// ACSM formula: kcal/min = MET × 3.5 × kg / 200.
    static func calories(met: Double, bodyWeightKg: Double, minutes: Double) -> Int {
        Int((met * 3.5 * bodyWeightKg / 200 * minutes).rounded())
    }
}
