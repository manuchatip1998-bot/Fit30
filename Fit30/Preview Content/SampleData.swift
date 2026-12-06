//
//  SampleData.swift
//  Fit30
//
//  Seeds an in-memory store with ~9 days of realistic history for SwiftUI
//  previews and UI tests (`AppContainer.preview()`).
//

import Foundation

@MainActor
enum SampleData {
    static func seed(into app: AppContainer, pastDays: Int = 9) {
        let profile = app.profile
        let start = Date.now.startOfDay.adding(days: -pastDays)
        profile.programStartDate = start
        profile.hasCompletedOnboarding = true
        profile.healthKitEnabled = false
        profile.acknowledgedSupplementWarningAt = nil

        let feels: [ExerciseFeel] = [.justRight, .easy, .justRight, .hard, .easy]
        var weight = 95.0

        for offset in 0..<pastDays {
            let dayNumber = offset + 1
            let date = start.adding(days: offset)

            // Workout — skip one day to make the calendar realistic.
            if offset != 4 {
                let day = app.workoutDay(dayNumber)
                let log = app.workoutRepository.startOrResume(day: day, kneeMode: false)
                log.startedAt = date.addingTimeInterval(18 * 3600)
                for (index, exercise) in log.exercises.enumerated() {
                    exercise.sets = exercise.sets.map { set in
                        var copy = set
                        copy.isDone = true
                        return copy
                    }
                    exercise.isCompleted = true
                    exercise.completedAt = date.addingTimeInterval(18 * 3600 + Double(index) * 420)
                    exercise.feel = feels[(index + offset) % feels.count]
                }
                app.workoutRepository.complete(
                    log,
                    at: date.addingTimeInterval(18 * 3600 + Double(day.estimatedMinutes) * 60),
                    calories: day.estimatedCalories,
                    averageHeartRate: 118 + Double(offset % 4) * 6
                )
            }

            // Meals — mostly on plan.
            if let plan = app.mealPlanService.plan(forDay: dayNumber) {
                for (index, meal) in plan.meals.enumerated() where !(offset == 2 && index == 3) {
                    app.mealRepository.setEaten(true, meal: meal, plannedMealID: meal.id, dayNumber: dayNumber, date: date)
                }
            }

            // Water — 3.0–4.0 L.
            let glasses = [500, 750, 500, 250, 750, 500, 500] + (offset.isMultiple(of: 3) ? [] : [250, 250])
            for (index, amount) in glasses.enumerated() {
                app.waterRepository.add(amount, at: date.addingTimeInterval(Double(7 + index * 2) * 3600), source: "app")
            }

            // Sleep — 6.8 to 8.1 hours.
            let wake = date.addingTimeInterval(6.5 * 3600)
            let hours = 6.8 + Double((offset * 37) % 14) / 10
            let bed = wake.addingTimeInterval(-hours * 3600)
            let quality = 3 + offset % 3
            let score = SleepScoreCalculator.score(
                bedtime: bed,
                wakeTime: wake,
                goalHours: profile.sleepGoalHours,
                targetBedtimeMinutes: profile.reminderBedtimeMinutes,
                quality: quality
            )
            app.sleepRepository.upsert(bedtime: bed, wakeTime: wake, quality: quality, score: score, source: "app")

            // Weigh-ins every other day with a gentle downward trend.
            if offset.isMultiple(of: 2) {
                weight -= 0.35 + Double(offset % 3) * 0.1
                app.measurementRepository.add(
                    BodyMeasurement(
                        date: date.addingTimeInterval(7 * 3600),
                        weightKg: (weight * 10).rounded() / 10,
                        bodyFatPercent: 28.5 - Double(offset) * 0.12,
                        waistCm: 104 - Double(offset) * 0.25,
                        chestCm: offset == 0 ? 112 : nil,
                        armCm: offset == 0 ? 37 : nil,
                        thighCm: offset == 0 ? 63 : nil,
                        hipCm: offset == 0 ? 110 : nil,
                        neckCm: offset == 0 ? 42 : nil
                    )
                )
            }
        }

        profile.currentWeightKg = (weight * 10).rounded() / 10

        // Today: breakfast eaten, some water.
        let today = app.todayDayNumber
        if let plan = app.mealPlanService.plan(forDay: today) {
            app.mealRepository.setEaten(true, meal: plan.breakfast, plannedMealID: plan.breakfast.id, dayNumber: today, date: .now)
        }
        app.waterRepository.add(500, at: .now.addingTimeInterval(-3 * 3600), source: "app")
        app.waterRepository.add(750, at: .now.addingTimeInterval(-3600), source: "watch")

        app.profileRepository.save()
        for achievement in AchievementEvaluator.newlyUnlocked(
            AchievementCatalog.all,
            context: app.progressContext(),
            level: app.levelInfo().level,
            alreadyUnlocked: []
        ) {
            app.achievementRepository.unlock(achievement.id, at: .now.adding(days: -1))
        }
        profile.lastCelebratedLevel = app.levelInfo().level
        app.profileRepository.save()
    }

    /// Single sample entities for component previews.
    static var sampleExercise: Exercise { ExerciseLibrary.exercise(id: "db_bench_press") ?? ExerciseLibrary.all[0] }
    static var sampleMeal: Meal? { MealLibrary.all.first }
}
