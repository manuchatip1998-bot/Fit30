//
//  SmartRecommendationEngine.swift
//  Fit30
//
//  Rules:
//  • Weight has not decreased for 2 weeks → reduce 100–150 kcal,
//    walk +2,000 steps, increase protein.
//  • An exercise has become easy → increase the dumbbell.
//  • Plus hydration, sleep, protein, steps and knee-care nudges.
//

import Foundation

struct SmartRecommendationEngine: Sendable {
    /// Weight change (kg) below which two weeks count as a plateau.
    var plateauThresholdKg: Double = 0.2
    /// Never cut more than this in total via recommendations.
    var maximumCalorieReduction: Int = 300

    func recommendations(for input: RecommendationInput) -> [Recommendation] {
        var result: [Recommendation] = []

        if detectPlateau(weights: input.weights, today: input.today) {
            let canReduce = input.currentCalorieAdjustment > -maximumCalorieReduction
            result.append(
                Recommendation(
                    id: "plateau",
                    kind: .plateau,
                    title: "Weight plateau — 2 weeks",
                    message: "Your weight hasn't dropped in 14 days. Small, sustainable changes will restart progress.",
                    symbol: "chart.line.flattrend.xyaxis",
                    priority: 0,
                    bulletPoints: [
                        canReduce
                            ? "Reduce daily calories by 100–150 kcal (e.g. ⅓ cup less rice at dinner)."
                            : "Calories are already reduced by \(abs(input.currentCalorieAdjustment)) kcal — keep them steady and focus on steps.",
                        "Walk an extra 2,000 steps per day (≈ 15–20 minutes).",
                        "Increase protein toward 190 g to protect muscle.",
                        "Check consistency: weigh in at the same time, after the bathroom, before eating."
                    ],
                    calorieAdjustment: canReduce ? -150 : nil
                )
            )
        }

        result += increaseWeightRecommendations(history: input.exerciseHistory)

        if let protein = input.averageProtein7d, protein < input.proteinTarget * 0.9 {
            let gap = Int((input.proteinTarget - protein).rounded())
            result.append(
                Recommendation(
                    id: "protein",
                    kind: .protein,
                    title: "Increase protein",
                    message: "You're averaging \(Int(protein)) g/day — about \(gap) g below target.",
                    symbol: "fork.knife",
                    priority: 2,
                    bulletPoints: [
                        "Add a scoop of whey or 200 g Greek yogurt as a snack.",
                        "Add 2 egg whites or 50 g extra chicken to lunch and dinner.",
                        "Protein keeps you full and preserves muscle while losing fat."
                    ],
                    calorieAdjustment: nil
                )
            )
        }

        if let water = input.averageWaterMl7d, water < Int(Double(input.waterGoalMl) * 0.8) {
            result.append(
                Recommendation(
                    id: "hydration",
                    kind: .hydration,
                    title: "Drink more water",
                    message: "7-day average: \((Double(water) / 1000).formatted(decimals: 1)) L. Your goal is \((Double(input.waterGoalMl) / 1000).formatted(decimals: 1)) L.",
                    symbol: "drop.fill",
                    priority: 3,
                    bulletPoints: [
                        "Drink 500 ml right after waking up.",
                        "Keep a 750 ml bottle next to you and refill it 4 times.",
                        "Drink a glass with every meal."
                    ],
                    calorieAdjustment: nil
                )
            )
        }

        if let sleep = input.averageSleepHours7d, sleep < input.sleepGoalHours - 0.5 {
            result.append(
                Recommendation(
                    id: "sleep",
                    kind: .sleep,
                    title: "Prioritise sleep",
                    message: "You're averaging \(sleep.formatted(decimals: 1)) h. Poor sleep increases hunger and slows fat loss.",
                    symbol: "moon.zzz.fill",
                    priority: 3,
                    bulletPoints: [
                        "Set a fixed bedtime and wind down 30 minutes before.",
                        "No caffeine after 2 PM.",
                        "Keep the bedroom cool and dark."
                    ],
                    calorieAdjustment: nil
                )
            )
        }

        if let steps = input.averageSteps7d, steps < input.stepGoal {
            result.append(
                Recommendation(
                    id: "steps",
                    kind: .steps,
                    title: "Move a little more",
                    message: "7-day average: \(steps.formatted()) steps. Goal: \(input.stepGoal.formatted()).",
                    symbol: "figure.walk",
                    priority: 4,
                    bulletPoints: [
                        "Take a 10-minute walk after lunch and dinner.",
                        "Walking is low impact and knee friendly."
                    ],
                    calorieAdjustment: nil
                )
            )
        }

        if input.recentPainReports > 0 {
            result.append(
                Recommendation(
                    id: "knee",
                    kind: .kneeCare,
                    title: "Protect your knee",
                    message: "You reported pain in \(input.recentPainReports) recent exercise(s).",
                    symbol: "bandage.fill",
                    priority: 1,
                    bulletPoints: [
                        "Turn on Knee Pain Mode to automatically use alternatives.",
                        "Stop any exercise that causes sharp pain.",
                        "See a physiotherapist if pain lasts more than a few days."
                    ],
                    calorieAdjustment: nil
                )
            )
        }

        if result.isEmpty {
            result.append(
                Recommendation(
                    id: "on-track",
                    kind: .onTrack,
                    title: "You're on track",
                    message: "Keep doing what you're doing — consistency wins.",
                    symbol: "checkmark.seal.fill",
                    priority: 9,
                    bulletPoints: [],
                    calorieAdjustment: nil
                )
            )
        }

        return result.sorted { $0.priority < $1.priority }
    }

    /// `true` when weigh-ins span at least 14 days and the recent average is not
    /// meaningfully lower than the average from ~2 weeks earlier.
    func detectPlateau(weights: [WeightPoint], today: Date, calendar: Calendar = .current) -> Bool {
        let sorted = weights.sorted { $0.date < $1.date }
        guard let first = sorted.first, first.date.days(until: today, calendar: calendar) >= 14 else { return false }

        let recent = sorted.filter { $0.date.days(until: today, calendar: calendar) <= 3 }
        let baseline = sorted.filter {
            let age = $0.date.days(until: today, calendar: calendar)
            return age >= 11 && age <= 17
        }
        guard !recent.isEmpty, !baseline.isEmpty else { return false }

        let recentAverage = recent.map(\.kg).reduce(0, +) / Double(recent.count)
        let baselineAverage = baseline.map(\.kg).reduce(0, +) / Double(baseline.count)
        return baselineAverage - recentAverage < plateauThresholdKg
    }

    func increaseWeightRecommendations(history: [ExercisePerformance]) -> [Recommendation] {
        let ids = Set(history.map(\.exerciseID))
        return ids.sorted().compactMap { id -> Recommendation? in
            guard let exercise = ExerciseLibrary.exercise(id: id),
                  let advice = ProgressiveOverloadEngine.advice(for: exercise, history: history),
                  advice.direction == .increase else { return nil }
            return Recommendation(
                id: "increase-\(id)",
                kind: .increaseWeight,
                title: "Increase \(exercise.name)",
                message: advice.reason,
                symbol: "arrow.up.circle.fill",
                priority: 1,
                bulletPoints: ["Next session: \(WeightRange.format(advice.suggestedKg)) kg"],
                calorieAdjustment: nil
            )
        }
    }
}
