//
//  AchievementCatalog.swift
//  Fit30
//

import Foundation

enum AchievementCatalog {
    static let all: [AchievementDefinition] = [
        AchievementDefinition(id: "first_workout", title: "First Rep", detail: "Complete your first workout.", symbol: "figure.strengthtraining.traditional", tier: .bronze, xpReward: 50, requirement: .workoutsCompleted(1)),
        AchievementDefinition(id: "workouts_7", title: "One Week Strong", detail: "Complete 7 workouts.", symbol: "dumbbell.fill", tier: .silver, xpReward: 100, requirement: .workoutsCompleted(7)),
        AchievementDefinition(id: "workouts_20", title: "Iron Habit", detail: "Complete 20 workouts.", symbol: "bolt.heart.fill", tier: .gold, xpReward: 200, requirement: .workoutsCompleted(20)),
        AchievementDefinition(id: "program_30", title: "Fit30 Finisher", detail: "Complete all 30 program days.", symbol: "trophy.fill", tier: .platinum, xpReward: 500, requirement: .programDaysCompleted(30)),
        AchievementDefinition(id: "streak_3", title: "On a Roll", detail: "Reach a 3-day streak.", symbol: "flame.fill", tier: .bronze, xpReward: 30, requirement: .streak(3)),
        AchievementDefinition(id: "streak_7", title: "Unbreakable Week", detail: "Reach a 7-day streak.", symbol: "flame.circle.fill", tier: .silver, xpReward: 100, requirement: .streak(7)),
        AchievementDefinition(id: "streak_14", title: "Two-Week Fire", detail: "Reach a 14-day streak.", symbol: "flame.fill", tier: .gold, xpReward: 200, requirement: .streak(14)),
        AchievementDefinition(id: "water_7", title: "Hydration Hero", detail: "Hit your water goal on 7 days.", symbol: "drop.fill", tier: .silver, xpReward: 80, requirement: .waterGoalDays(7)),
        AchievementDefinition(id: "sleep_7", title: "Dream Team", detail: "Hit your sleep goal on 7 nights.", symbol: "moon.stars.fill", tier: .silver, xpReward: 80, requirement: .sleepGoalDays(7)),
        AchievementDefinition(id: "meals_28", title: "Meal Prep Pro", detail: "Eat 28 planned meals.", symbol: "fork.knife.circle.fill", tier: .silver, xpReward: 80, requirement: .mealsEaten(28)),
        AchievementDefinition(id: "meals_100", title: "Nutrition Ninja", detail: "Eat 100 planned meals.", symbol: "leaf.fill", tier: .gold, xpReward: 200, requirement: .mealsEaten(100)),
        AchievementDefinition(id: "lost_2", title: "First 2 kg", detail: "Lose 2 kg from your starting weight.", symbol: "scalemass.fill", tier: .bronze, xpReward: 100, requirement: .weightLostKg(2)),
        AchievementDefinition(id: "lost_5", title: "Down 5 kg", detail: "Lose 5 kg from your starting weight.", symbol: "arrow.down.forward.circle.fill", tier: .gold, xpReward: 250, requirement: .weightLostKg(5)),
        AchievementDefinition(id: "lost_10", title: "Double Digits", detail: "Lose 10 kg from your starting weight.", symbol: "star.circle.fill", tier: .platinum, xpReward: 500, requirement: .weightLostKg(10)),
        AchievementDefinition(id: "measure_4", title: "Data Driven", detail: "Log 4 body measurements.", symbol: "ruler.fill", tier: .bronze, xpReward: 40, requirement: .measurementsLogged(4)),
        AchievementDefinition(id: "photos_4", title: "Transformation Diary", detail: "Add 4 progress photos.", symbol: "camera.fill", tier: .silver, xpReward: 80, requirement: .photosAdded(4)),
        AchievementDefinition(id: "perfect_1", title: "Perfect Day", detail: "Score 90+ on a single day.", symbol: "sparkles", tier: .silver, xpReward: 60, requirement: .perfectDays(1)),
        AchievementDefinition(id: "perfect_7", title: "Elite Week", detail: "Score 90+ on 7 days.", symbol: "crown.fill", tier: .gold, xpReward: 200, requirement: .perfectDays(7)),
        AchievementDefinition(id: "level_5", title: "Warrior Status", detail: "Reach level 5.", symbol: "shield.lefthalf.filled", tier: .gold, xpReward: 0, requirement: .levelReached(5))
    ]

    static func definition(id: String) -> AchievementDefinition? {
        all.first { $0.id == id }
    }
}
