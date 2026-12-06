//
//  WorkoutProgram.swift
//  Fit30
//
//  Templates (what the split contains) and prescriptions (what a specific
//  day asks for after progressive overload has been applied).
//

import Foundation

/// How an exercise progresses from week to week.
enum ProgressionStyle: Hashable, Sendable {
    /// Double progression with dumbbells: odd weeks base reps, even weeks
    /// `base + repStep`; load increases by the exercise's increment every 2 weeks.
    /// Week 1: 4×10 · Week 2: 4×12 · Week 3: +2.5 kg 4×10 · Week 4: +2.5 kg 4×12 …
    case dumbbell(repStep: Int)
    /// Bodyweight: add `step` reps every week.
    case reps(step: Int)
    /// Timed holds: add `stepSeconds` every week.
    case time(stepSeconds: Int)
    /// Cardio: add `stepMinutes` every week.
    case duration(stepMinutes: Int)
    /// Recovery/mobility work stays the same.
    case maintain
}

struct ExerciseTemplate: Hashable, Sendable {
    let exerciseID: String
    let sets: Int
    let reps: Int?
    let seconds: Int?
    let minutes: Int?
    let restSeconds: Int
    let progression: ProgressionStyle

    static func strength(_ id: String, sets: Int = 4, reps: Int = 10, rest: Int = 90, repStep: Int = 2) -> ExerciseTemplate {
        ExerciseTemplate(exerciseID: id, sets: sets, reps: reps, seconds: nil, minutes: nil, restSeconds: rest, progression: .dumbbell(repStep: repStep))
    }

    static func bodyweight(_ id: String, sets: Int = 3, reps: Int, rest: Int = 75, step: Int = 1) -> ExerciseTemplate {
        ExerciseTemplate(exerciseID: id, sets: sets, reps: reps, seconds: nil, minutes: nil, restSeconds: rest, progression: .reps(step: step))
    }

    static func timed(_ id: String, sets: Int = 3, seconds: Int, rest: Int = 60, step: Int = 10) -> ExerciseTemplate {
        ExerciseTemplate(exerciseID: id, sets: sets, reps: nil, seconds: seconds, minutes: nil, restSeconds: rest, progression: .time(stepSeconds: step))
    }

    static func cardio(_ id: String, minutes: Int, step: Int = 5) -> ExerciseTemplate {
        ExerciseTemplate(exerciseID: id, sets: 1, reps: nil, seconds: nil, minutes: minutes, restSeconds: 0, progression: .duration(stepMinutes: step))
    }

    static func intervals(_ id: String, rounds: Int, seconds: Int, rest: Int = 60) -> ExerciseTemplate {
        ExerciseTemplate(exerciseID: id, sets: rounds, reps: nil, seconds: seconds, minutes: nil, restSeconds: rest, progression: .time(stepSeconds: 15))
    }

    static func mobility(_ id: String, sets: Int = 2, seconds: Int, rest: Int = 15) -> ExerciseTemplate {
        ExerciseTemplate(exerciseID: id, sets: sets, reps: nil, seconds: seconds, minutes: nil, restSeconds: rest, progression: .maintain)
    }

    static func mobilityReps(_ id: String, sets: Int = 2, reps: Int, rest: Int = 15) -> ExerciseTemplate {
        ExerciseTemplate(exerciseID: id, sets: sets, reps: reps, seconds: nil, minutes: nil, restSeconds: rest, progression: .maintain)
    }
}

/// The overload applied to one exercise in a given week.
struct OverloadStep: Hashable, Sendable {
    let week: Int
    let weightIncrementKg: Double
    let addedReps: Int
    let addedSeconds: Int
    let addedMinutes: Int
    let summary: String

    static let none = OverloadStep(week: 1, weightIncrementKg: 0, addedReps: 0, addedSeconds: 0, addedMinutes: 0, summary: "Baseline week")
}

/// A fully resolved exercise for a specific program day.
struct ExercisePrescription: Identifiable, Hashable, Sendable {
    let dayNumber: Int
    let order: Int
    let exercise: Exercise
    let sets: Int
    let reps: Int?
    let seconds: Int?
    let minutes: Int?
    let restSeconds: Int
    let recommendedWeight: WeightRange?
    let overload: OverloadStep
    let estimatedCalories: Int
    let estimatedMinutes: Int
    /// `true` when Fit30 swapped the original exercise (knee mode / equipment).
    let isSubstitute: Bool
    let originalExerciseID: String?

    var id: String { "\(dayNumber)-\(order)-\(exercise.id)" }

    /// "4 × 10", "3 × 40 s" or "35 min".
    var volumeText: String {
        if let minutes { return "\(minutes) min" }
        if let reps { return "\(sets) × \(reps)" }
        if let seconds { return "\(sets) × \(seconds) s" }
        return "\(sets) sets"
    }

    var restText: String {
        restSeconds == 0 ? "No rest" : "\(restSeconds) s rest"
    }

    var weightText: String {
        recommendedWeight?.displayText ?? "Bodyweight"
    }

    /// Seconds of work in a single set (used by the session timer).
    var workSecondsPerSet: Int {
        if let minutes { return minutes * 60 }
        if let seconds { return seconds }
        return (reps ?? 10) * 4
    }
}

struct WorkoutDay: Identifiable, Hashable, Sendable {
    let dayNumber: Int
    let weekNumber: Int
    let date: Date
    let focus: WorkoutFocus
    let exercises: [ExercisePrescription]
    let warmUp: [String]
    let coolDown: [String]

    var id: Int { dayNumber }

    var title: String { "Day \(dayNumber) · \(focus.shortTitle)" }

    /// Includes ~5 min warm-up and ~5 min cool-down.
    var estimatedMinutes: Int { exercises.reduce(10) { $0 + $1.estimatedMinutes } }

    var estimatedCalories: Int { exercises.reduce(35) { $0 + $1.estimatedCalories } }

    var difficulty: Difficulty {
        exercises.map(\.exercise.difficulty).max() ?? .beginner
    }

    var totalSets: Int { exercises.reduce(0) { $0 + $1.sets } }

    var muscleGroups: [MuscleGroup] {
        var seen = Set<MuscleGroup>()
        return exercises.map(\.exercise.primaryMuscle).filter { seen.insert($0).inserted }
    }

    var weekProgressionSummary: String { ProgressiveOverloadEngine.weekSummary(for: weekNumber) }
}
