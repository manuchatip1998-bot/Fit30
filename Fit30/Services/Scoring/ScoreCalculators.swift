//
//  ScoreCalculators.swift
//  Fit30
//
//  Daily score (0–100), sleep score (0–100) and streak calculations.
//

import Foundation

enum DailyScoreCalculator {
    /// Workout 30 · Nutrition 25 · Water 20 · Sleep 15 · Steps 10.
    static func score(_ metrics: DailyMetrics) -> DailyScore {
        func clamp(_ value: Double) -> Double { min(max(value, 0), 1) }

        let workoutRatio = metrics.workoutCompleted ? 1 : clamp(metrics.exerciseCompletion)
        let workout = Int((workoutRatio * 30).rounded())

        let mealRatio = metrics.mealsPlanned > 0 ? clamp(Double(metrics.mealsEaten) / Double(metrics.mealsPlanned)) : 0
        let proteinRatio = metrics.proteinTarget > 0 ? clamp(metrics.proteinConsumed / metrics.proteinTarget) : 0
        // Eating far above the calorie target removes nutrition points.
        let overshoot = metrics.calorieTarget > 0
            ? max(Double(metrics.caloriesConsumed - metrics.calorieTarget) / Double(metrics.calorieTarget), 0)
            : 0
        let nutrition = Int(((mealRatio * 15 + proteinRatio * 10) * (1 - clamp(overshoot * 2))).rounded())

        let waterRatio = metrics.waterGoalMl > 0 ? clamp(Double(metrics.waterMl) / Double(metrics.waterGoalMl)) : 0
        let water = Int((waterRatio * 20).rounded())

        let sleepRatio = metrics.sleepHours.map { clamp($0 / max(metrics.sleepGoalHours, 1)) } ?? 0
        let sleep = Int((sleepRatio * 15).rounded())

        let stepRatio = metrics.stepGoal > 0 ? clamp(Double(metrics.steps) / Double(metrics.stepGoal)) : 0
        let steps = Int((stepRatio * 10).rounded())

        let components = [
            ScoreComponent(name: "Workout", symbol: "dumbbell.fill", points: workout, maxPoints: 30),
            ScoreComponent(name: "Nutrition", symbol: "fork.knife", points: nutrition, maxPoints: 25),
            ScoreComponent(name: "Water", symbol: "drop.fill", points: water, maxPoints: 20),
            ScoreComponent(name: "Sleep", symbol: "moon.zzz.fill", points: sleep, maxPoints: 15),
            ScoreComponent(name: "Steps", symbol: "figure.walk", points: steps, maxPoints: 10)
        ]
        return DailyScore(total: components.reduce(0) { $0 + $1.points }, components: components)
    }
}

enum SleepScoreCalculator {
    /// Duration 60 · Bedtime consistency 20 · Self-rated quality 20.
    static func score(
        bedtime: Date,
        wakeTime: Date,
        goalHours: Double,
        targetBedtimeMinutes: Int,
        quality: Int?
    ) -> Int {
        let hours = max(wakeTime.timeIntervalSince(bedtime), 0) / 3600
        var durationPoints = min(hours / max(goalHours, 1), 1) * 60
        if hours > 10 { durationPoints -= min((hours - 10) * 10, 20) }

        // Minutes between actual and target bedtime, wrapping around midnight.
        let actual = bedtime.minutesFromMidnight
        let raw = abs(actual - targetBedtimeMinutes)
        let difference = min(raw, 1440 - raw)
        let consistencyPoints: Double
        switch difference {
        case ...30: consistencyPoints = 20
        case 31...180: consistencyPoints = 20 * (1 - Double(difference - 30) / 150)
        default: consistencyPoints = 0
        }

        let qualityPoints = quality.map { Double(min(max($0, 1), 5)) / 5 * 20 } ?? 14
        let total = durationPoints + consistencyPoints + qualityPoints
        return Int(min(max(total, 0), 100).rounded())
    }

    static func label(for score: Int) -> String {
        switch score {
        case 85...: "Excellent"
        case 70..<85: "Good"
        case 50..<70: "Fair"
        default: "Poor"
        }
    }
}

enum StreakCalculator {
    /// Consecutive completed days ending today (or yesterday if today is not done yet).
    static func currentStreak(completedDays: Set<Date>, today: Date = .now, calendar: Calendar = .current) -> Int {
        let days = Set(completedDays.map { calendar.startOfDay(for: $0) })
        var cursor = calendar.startOfDay(for: today)
        if !days.contains(cursor) {
            cursor = cursor.adding(days: -1, calendar: calendar)
        }
        var streak = 0
        while days.contains(cursor) {
            streak += 1
            cursor = cursor.adding(days: -1, calendar: calendar)
        }
        return streak
    }

    static func longestStreak(completedDays: Set<Date>, calendar: Calendar = .current) -> Int {
        let sorted = Set(completedDays.map { calendar.startOfDay(for: $0) }).sorted()
        var longest = 0
        var current = 0
        var previous: Date?
        for day in sorted {
            if let previous, previous.days(until: day, calendar: calendar) == 1 {
                current += 1
            } else {
                current = 1
            }
            longest = max(longest, current)
            previous = day
        }
        return longest
    }
}
