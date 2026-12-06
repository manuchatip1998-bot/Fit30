//
//  Insights.swift
//  Fit30
//
//  Inputs/outputs for the scoring and recommendation engines.
//

import Foundation

struct WeightPoint: Hashable, Sendable {
    let date: Date
    let kg: Double
}

/// One logged performance of an exercise (used for overload decisions).
struct ExercisePerformance: Hashable, Sendable {
    let date: Date
    let exerciseID: String
    let weightKg: Double?
    let repsPerSet: [Int]
    let targetReps: Int?
    let feel: ExerciseFeel?

    var completedAllTargetReps: Bool {
        guard let targetReps, !repsPerSet.isEmpty else { return false }
        return repsPerSet.allSatisfy { $0 >= targetReps }
    }
}

struct DailyMetrics: Hashable, Sendable {
    var exerciseCompletion: Double = 0
    var workoutCompleted: Bool = false
    var mealsEaten: Int = 0
    var mealsPlanned: Int = 4
    var caloriesConsumed: Int = 0
    var calorieTarget: Int = 2300
    var proteinConsumed: Double = 0
    var proteinTarget: Double = 180
    var waterMl: Int = 0
    var waterGoalMl: Int = 3750
    var sleepHours: Double? = nil
    var sleepGoalHours: Double = 7.75
    var steps: Int = 0
    var stepGoal: Int = 8000
}

struct ScoreComponent: Identifiable, Hashable, Sendable {
    let name: String
    let symbol: String
    let points: Int
    let maxPoints: Int

    var id: String { name }
    var ratio: Double { maxPoints == 0 ? 0 : Double(points) / Double(maxPoints) }
}

struct DailyScore: Hashable, Sendable {
    let total: Int
    let components: [ScoreComponent]

    var grade: String {
        switch total {
        case 90...: "Elite"
        case 75..<90: "Strong"
        case 55..<75: "Solid"
        case 30..<55: "Warming Up"
        default: "Let's Go"
        }
    }

    static let empty = DailyScore(total: 0, components: [])
}

enum RecommendationKind: String, Sendable {
    case plateau, increaseWeight, protein, hydration, sleep, steps, kneeCare, recovery, onTrack
}

struct Recommendation: Identifiable, Hashable, Sendable {
    let id: String
    let kind: RecommendationKind
    let title: String
    let message: String
    let symbol: String
    /// Lower = more important.
    let priority: Int
    let bulletPoints: [String]
    /// A suggested change to the daily calorie target (negative = reduce).
    let calorieAdjustment: Int?
}

struct RecommendationInput: Sendable {
    var today: Date
    var weights: [WeightPoint]
    var averageProtein7d: Double?
    var proteinTarget: Double
    var averageSteps7d: Int?
    var stepGoal: Int
    var averageWaterMl7d: Int?
    var waterGoalMl: Int
    var averageSleepHours7d: Double?
    var sleepGoalHours: Double
    var exerciseHistory: [ExercisePerformance]
    var currentCalorieAdjustment: Int
    var recentPainReports: Int
}
