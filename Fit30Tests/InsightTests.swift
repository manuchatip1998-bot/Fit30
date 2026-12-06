//
//  InsightTests.swift
//  Fit30Tests
//

import Foundation
import Testing
@testable import Fit30

@Suite("Smart recommendations, scores, streaks and levels")
struct InsightTests {
    let today = Date.now.startOfDay

    private func weights(_ values: (Int) -> Double) -> [WeightPoint] {
        (0...20).map { WeightPoint(date: today.adding(days: -20 + $0), kg: values($0)) }
    }

    private func input(weights: [WeightPoint], history: [ExercisePerformance] = []) -> RecommendationInput {
        RecommendationInput(
            today: today, weights: weights,
            averageProtein7d: 185, proteinTarget: 180,
            averageSteps7d: 9_000, stepGoal: 8_000,
            averageWaterMl7d: 3_800, waterGoalMl: 3_750,
            averageSleepHours7d: 7.8, sleepGoalHours: 7.75,
            exerciseHistory: history, currentCalorieAdjustment: 0, recentPainReports: 0
        )
    }

    @Test("Flat weight for 2 weeks → reduce 100–150 kcal, +2,000 steps, more protein")
    func plateau() {
        let engine = SmartRecommendationEngine()
        let flat = weights { 93 + ($0.isMultiple(of: 2) ? 0.1 : -0.1) }
        #expect(engine.detectPlateau(weights: flat, today: today))
        let plateau = engine.recommendations(for: input(weights: flat)).first { $0.kind == .plateau }
        #expect(plateau?.calorieAdjustment == -150)
        #expect(plateau?.bulletPoints.contains { $0.contains("2,000 steps") } == true)
        #expect(plateau?.bulletPoints.contains { $0.lowercased().contains("protein") } == true)
    }

    @Test("Falling weight is not a plateau")
    func noPlateau() {
        let engine = SmartRecommendationEngine()
        #expect(!engine.detectPlateau(weights: weights { 95 - Double($0) * 0.12 }, today: today))
    }

    @Test("Fewer than 14 days of data is never a plateau")
    func notEnoughData() {
        let engine = SmartRecommendationEngine()
        let short = (0...7).map { WeightPoint(date: today.adding(days: -$0), kg: 93) }
        #expect(!engine.detectPlateau(weights: short, today: today))
    }

    @Test("Easy exercise → increase dumbbell recommendation")
    func increaseRecommendation() {
        let history = [ExercisePerformance(date: today, exerciseID: "db_rdl", weightKg: 17.5, repsPerSet: [10, 10, 10, 10], targetReps: 10, feel: .easy)]
        let recs = SmartRecommendationEngine().recommendations(for: input(weights: [], history: history))
        #expect(recs.contains { $0.kind == .increaseWeight && $0.id == "increase-db_rdl" })
    }

    @Test("Perfect day scores 100; empty day scores 0")
    func dailyScore() {
        let perfect = DailyMetrics(exerciseCompletion: 1, workoutCompleted: true, mealsEaten: 4, mealsPlanned: 4, caloriesConsumed: 2300, calorieTarget: 2300, proteinConsumed: 180, proteinTarget: 180, waterMl: 3750, waterGoalMl: 3750, sleepHours: 8, sleepGoalHours: 7.75, steps: 8000, stepGoal: 8000)
        #expect(DailyScoreCalculator.score(perfect).total == 100)
        #expect(DailyScoreCalculator.score(DailyMetrics()).total == 0)
    }

    @Test("Sleep score rewards 8 h at the target bedtime")
    func sleepScore() {
        let bed = Date.at(minutes: 22 * 60 + 30, on: today.adding(days: -1))
        let good = SleepScoreCalculator.score(bedtime: bed, wakeTime: bed.addingTimeInterval(8 * 3600), goalHours: 7.75, targetBedtimeMinutes: 22 * 60 + 30, quality: 5)
        let poor = SleepScoreCalculator.score(bedtime: bed.addingTimeInterval(3 * 3600), wakeTime: bed.addingTimeInterval(8 * 3600), goalHours: 7.75, targetBedtimeMinutes: 22 * 60 + 30, quality: 2)
        #expect(good == 100)
        #expect(poor < 60)
    }

    @Test("Streaks count consecutive completed days")
    func streaks() {
        let days: Set<Date> = [today, today.adding(days: -1), today.adding(days: -2), today.adding(days: -5)]
        #expect(StreakCalculator.currentStreak(completedDays: days, today: today) == 3)
        #expect(StreakCalculator.longestStreak(completedDays: days) == 3)
        let yesterdayOnly: Set<Date> = [today.adding(days: -1), today.adding(days: -2)]
        #expect(StreakCalculator.currentStreak(completedDays: yesterdayOnly, today: today) == 2)
    }

    @Test("Level thresholds 0 / 250 / 750 / 1500 XP")
    func levels() {
        #expect(LevelSystem.level(forXP: 0).level == 1)
        #expect(LevelSystem.level(forXP: 249).level == 1)
        #expect(LevelSystem.level(forXP: 250).level == 2)
        #expect(LevelSystem.level(forXP: 750).level == 3)
        #expect(LevelSystem.level(forXP: 1500).level == 4)
    }

    @Test("Achievements unlock once their requirement is met")
    func achievements() {
        var context = ProgressContext()
        context.workoutsCompleted = 7
        context.longestStreak = 3
        let unlocked = AchievementEvaluator.newlyUnlocked(AchievementCatalog.all, context: context, level: 1, alreadyUnlocked: ["first_workout"])
        let ids = Set(unlocked.map(\.id))
        #expect(ids.contains("workouts_7"))
        #expect(ids.contains("streak_3"))
        #expect(!ids.contains("first_workout"))
        #expect(!ids.contains("workouts_20"))
    }

    @Test("BMI and Navy body-fat estimate")
    func bodyMath() {
        #expect(abs(BodyMath.bmi(weightKg: 95, heightCm: 183) - 28.37) < 0.01)
        let bodyFat = BodyMath.navyBodyFat(gender: .male, heightCm: 183, waistCm: 104, neckCm: 42, hipCm: nil)
        #expect(bodyFat != nil)
        #expect((bodyFat ?? 0) > 20 && (bodyFat ?? 0) < 35)
    }
}
