//
//  WorkoutLog.swift
//  Fit30
//

import Foundation
import SwiftData

/// One performed set.
struct SetEntry: Codable, Hashable, Sendable {
    var reps: Int
    var weightKg: Double
    var seconds: Int
    var isDone: Bool

    init(reps: Int = 0, weightKg: Double = 0, seconds: Int = 0, isDone: Bool = false) {
        self.reps = reps
        self.weightKg = weightKg
        self.seconds = seconds
        self.isDone = isDone
    }
}

@Model
final class WorkoutLog {
    var dayNumber: Int
    /// Start of the calendar day this workout belongs to.
    var date: Date
    var focusRaw: String
    var startedAt: Date?
    var completedAt: Date?
    var isCompleted: Bool
    var durationSeconds: Int
    var caloriesBurned: Int
    var averageHeartRate: Double?
    var notes: String
    var usedKneeMode: Bool

    @Relationship(deleteRule: .cascade, inverse: \ExerciseLog.workout)
    var exercises: [ExerciseLog] = []

    init(dayNumber: Int, date: Date, focus: WorkoutFocus, usedKneeMode: Bool = false) {
        self.dayNumber = dayNumber
        self.date = Calendar.current.startOfDay(for: date)
        self.focusRaw = focus.rawValue
        self.startedAt = nil
        self.completedAt = nil
        self.isCompleted = false
        self.durationSeconds = 0
        self.caloriesBurned = 0
        self.averageHeartRate = nil
        self.notes = ""
        self.usedKneeMode = usedKneeMode
    }

    var focus: WorkoutFocus { WorkoutFocus(rawValue: focusRaw) ?? .recovery }

    var sortedExercises: [ExerciseLog] { exercises.sorted { $0.order < $1.order } }

    var completedExerciseCount: Int { exercises.filter(\.isCompleted).count }

    var completionRatio: Double {
        guard !exercises.isEmpty else { return isCompleted ? 1 : 0 }
        return Double(completedExerciseCount) / Double(exercises.count)
    }

    /// Total kg moved (reps × kg) across completed sets.
    var totalVolumeKg: Double { exercises.reduce(0) { $0 + $1.volumeKg } }
}

@Model
final class ExerciseLog {
    var exerciseID: String
    var exerciseName: String
    var order: Int
    var isCompleted: Bool
    var isSubstitute: Bool
    var targetSets: Int
    var targetReps: Int?
    var targetSeconds: Int?
    var targetMinutes: Int?
    var recommendedWeightKg: Double?
    var sets: [SetEntry]
    var feelRaw: String?
    var completedAt: Date?
    /// Original exercise the user reported pain on before swapping to an alternative.
    var painReportedExerciseID: String?
    var painReportedAt: Date?
    var workout: WorkoutLog?

    init(prescription: ExercisePrescription) {
        self.exerciseID = prescription.exercise.id
        self.exerciseName = prescription.exercise.name
        self.order = prescription.order
        self.isCompleted = false
        self.isSubstitute = prescription.isSubstitute
        self.targetSets = prescription.sets
        self.targetReps = prescription.reps
        self.targetSeconds = prescription.seconds
        self.targetMinutes = prescription.minutes
        self.recommendedWeightKg = prescription.recommendedWeight?.suggestedKg
        self.sets = (0..<prescription.sets).map { _ in
            SetEntry(
                reps: prescription.reps ?? 0,
                weightKg: prescription.recommendedWeight?.suggestedKg ?? 0,
                seconds: prescription.seconds ?? (prescription.minutes ?? 0) * 60,
                isDone: false
            )
        }
        self.feelRaw = nil
        self.completedAt = nil
        self.painReportedExerciseID = nil
        self.painReportedAt = nil
    }

    var feel: ExerciseFeel? {
        get { feelRaw.flatMap(ExerciseFeel.init(rawValue:)) }
        set { feelRaw = newValue?.rawValue }
    }

    var completedSets: Int { sets.filter(\.isDone).count }

    var volumeKg: Double {
        sets.filter(\.isDone).reduce(0) { $0 + Double($1.reps) * $1.weightKg }
    }

    var topWeightKg: Double? {
        sets.filter(\.isDone).map(\.weightKg).filter { $0 > 0 }.max()
    }

    /// A pain report on the original exercise (kept after a knee-friendly swap).
    var painEvent: ExercisePerformance? {
        guard let id = painReportedExerciseID else { return nil }
        return ExercisePerformance(date: painReportedAt ?? completedAt ?? .now, exerciseID: id, weightKg: nil, repsPerSet: [], targetReps: nil, feel: .pain)
    }

    func performance(on date: Date) -> ExercisePerformance {
        ExercisePerformance(
            date: date,
            exerciseID: exerciseID,
            weightKg: topWeightKg,
            repsPerSet: sets.filter(\.isDone).map(\.reps),
            targetReps: targetReps,
            feel: feel
        )
    }
}
