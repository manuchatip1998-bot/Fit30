//
//  Fit30Snapshot.swift
//  Fit30 (Shared)
//
//  A lightweight, Codable summary of "today" that the iOS app publishes for
//  widgets (via the App Group) and the Apple Watch (via WatchConnectivity).
//

import Foundation

struct Fit30Snapshot: Codable, Equatable, Sendable {
    var generatedAt: Date
    var dayNumber: Int
    var totalDays: Int

    var workoutTitle: String
    var workoutFocus: String
    var workoutSymbol: String
    var workoutCompleted: Bool
    var exercisesCompleted: Int
    var exercisesTotal: Int
    var programCompletion: Double

    var caloriesConsumed: Int
    var calorieTarget: Int
    var proteinConsumed: Int
    var proteinTarget: Int

    var waterMl: Int
    var waterGoalMl: Int

    var streak: Int
    var dailyScore: Int

    // MARK: Derived values

    var waterProgress: Double { Self.ratio(Double(waterMl), Double(waterGoalMl)) }
    var calorieProgress: Double { Self.ratio(Double(caloriesConsumed), Double(calorieTarget)) }
    var proteinProgress: Double { Self.ratio(Double(proteinConsumed), Double(proteinTarget)) }
    var exerciseProgress: Double {
        workoutCompleted ? 1 : Self.ratio(Double(exercisesCompleted), Double(exercisesTotal))
    }
    var caloriesRemaining: Int { max(calorieTarget - caloriesConsumed, 0) }
    var proteinRemaining: Int { max(proteinTarget - proteinConsumed, 0) }
    var waterRemainingMl: Int { max(waterGoalMl - waterMl, 0) }

    /// `true` when the snapshot was generated on the same calendar day as `date`.
    func isCurrent(on date: Date = .now, calendar: Calendar = .current) -> Bool {
        calendar.isDate(generatedAt, inSameDayAs: date)
    }

    /// Returns a copy reset for a new day (used by widgets when the app has not
    /// refreshed the snapshot yet today).
    func rolledOver(to date: Date = .now) -> Fit30Snapshot {
        var copy = self
        copy.generatedAt = date
        copy.workoutCompleted = false
        copy.exercisesCompleted = 0
        copy.caloriesConsumed = 0
        copy.proteinConsumed = 0
        copy.waterMl = 0
        copy.dailyScore = 0
        return copy
    }

    private static func ratio(_ value: Double, _ total: Double) -> Double {
        guard total > 0 else { return 0 }
        return min(max(value / total, 0), 1)
    }

    static let placeholder = Fit30Snapshot(
        generatedAt: .now,
        dayNumber: 1,
        totalDays: 30,
        workoutTitle: "Push Day",
        workoutFocus: "Push",
        workoutSymbol: "figure.strengthtraining.traditional",
        workoutCompleted: false,
        exercisesCompleted: 2,
        exercisesTotal: 6,
        programCompletion: 0.1,
        caloriesConsumed: 1240,
        calorieTarget: 2300,
        proteinConsumed: 96,
        proteinTarget: 180,
        waterMl: 1750,
        waterGoalMl: 3750,
        streak: 3,
        dailyScore: 64
    )
}

/// Summary of a workout recorded on Apple Watch and sent to the iPhone.
struct WatchWorkoutSummary: Codable, Equatable, Sendable {
    var dayNumber: Int?
    var startDate: Date
    var endDate: Date
    var activeCalories: Double
    var averageHeartRate: Double?
    var maxHeartRate: Double?

    var duration: TimeInterval { endDate.timeIntervalSince(startDate) }
}
