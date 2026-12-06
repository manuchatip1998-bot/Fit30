//
//  GamificationEngine.swift
//  Fit30
//
//  XP is derived from logged data (never stored), so it can't be double
//  counted. Levels follow a triangular curve: L2 = 250 XP, L3 = 750, L4 = 1500 …
//

import Foundation

enum XPRules {
    static let workoutCompleted = 100
    static let exerciseCompleted = 5
    static let mealEaten = 10
    static let waterGoalDay = 20
    static let sleepGoalDay = 20
    static let measurementLogged = 15
    static let photoAdded = 25
    static let perfectDay = 30
}

enum LevelSystem {
    static let titles = [
        "Rookie", "Committed", "Grinder", "Athlete", "Warrior",
        "Beast", "Machine", "Legend", "Titan", "Fit30 Master"
    ]

    /// Total XP required to reach `level` (level 1 = 0 XP).
    static func xpRequired(forLevel level: Int) -> Int {
        let n = max(level - 1, 0)
        return 250 * n * (n + 1) / 2
    }

    static func level(forXP xp: Int) -> LevelInfo {
        var level = 1
        while xpRequired(forLevel: level + 1) <= xp { level += 1 }
        let floor = xpRequired(forLevel: level)
        let next = xpRequired(forLevel: level + 1)
        let title = titles[min(level - 1, titles.count - 1)]
        return LevelInfo(level: level, title: title, totalXP: xp, xpIntoLevel: xp - floor, xpForNextLevel: next - floor)
    }

    static func totalXP(for context: ProgressContext) -> Int {
        context.workoutsCompleted * XPRules.workoutCompleted
            + context.exercisesCompleted * XPRules.exerciseCompleted
            + context.mealsEaten * XPRules.mealEaten
            + context.waterGoalDays * XPRules.waterGoalDay
            + context.sleepGoalDays * XPRules.sleepGoalDay
            + context.measurementsLogged * XPRules.measurementLogged
            + context.photosAdded * XPRules.photoAdded
            + context.perfectDays * XPRules.perfectDay
            + context.achievementXP
    }
}

enum AchievementEvaluator {
    /// Progress toward a badge in 0…1.
    static func progress(of definition: AchievementDefinition, context: ProgressContext, level: Int) -> Double {
        func ratio(_ value: Double, _ goal: Double) -> Double { goal <= 0 ? 1 : min(value / goal, 1) }
        switch definition.requirement {
        case .workoutsCompleted(let goal): return ratio(Double(context.workoutsCompleted), Double(goal))
        case .streak(let goal): return ratio(Double(context.longestStreak), Double(goal))
        case .waterGoalDays(let goal): return ratio(Double(context.waterGoalDays), Double(goal))
        case .sleepGoalDays(let goal): return ratio(Double(context.sleepGoalDays), Double(goal))
        case .mealsEaten(let goal): return ratio(Double(context.mealsEaten), Double(goal))
        case .weightLostKg(let goal): return ratio(context.weightLostKg, goal)
        case .measurementsLogged(let goal): return ratio(Double(context.measurementsLogged), Double(goal))
        case .photosAdded(let goal): return ratio(Double(context.photosAdded), Double(goal))
        case .programDaysCompleted(let goal): return ratio(Double(context.programDaysCompleted), Double(goal))
        case .levelReached(let goal): return ratio(Double(level), Double(goal))
        case .perfectDays(let goal): return ratio(Double(context.perfectDays), Double(goal))
        }
    }

    static func isUnlocked(_ definition: AchievementDefinition, context: ProgressContext, level: Int) -> Bool {
        progress(of: definition, context: context, level: level) >= 1
    }

    static func newlyUnlocked(
        _ definitions: [AchievementDefinition],
        context: ProgressContext,
        level: Int,
        alreadyUnlocked: Set<String>
    ) -> [AchievementDefinition] {
        definitions.filter { !alreadyUnlocked.contains($0.id) && isUnlocked($0, context: context, level: level) }
    }
}
