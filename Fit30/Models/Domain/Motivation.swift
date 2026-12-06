//
//  Motivation.swift
//  Fit30
//
//  Achievements, XP events and levels.
//

import Foundation

enum AchievementRequirement: Hashable, Sendable {
    case workoutsCompleted(Int)
    case streak(Int)
    case waterGoalDays(Int)
    case sleepGoalDays(Int)
    case mealsEaten(Int)
    case weightLostKg(Double)
    case measurementsLogged(Int)
    case photosAdded(Int)
    case programDaysCompleted(Int)
    case levelReached(Int)
    case perfectDays(Int)
}

enum BadgeTier: String, Sendable {
    case bronze, silver, gold, platinum

    var colorHex: UInt32 {
        switch self {
        case .bronze: 0xCD7F32
        case .silver: 0xC0C7D1
        case .gold: 0xFFC83D
        case .platinum: 0x9FE7FF
        }
    }
}

struct AchievementDefinition: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let detail: String
    let symbol: String
    let tier: BadgeTier
    let xpReward: Int
    let requirement: AchievementRequirement
}

/// Everything needed to evaluate achievements, XP and levels.
struct ProgressContext: Hashable, Sendable {
    var workoutsCompleted: Int = 0
    var exercisesCompleted: Int = 0
    var currentStreak: Int = 0
    var longestStreak: Int = 0
    var waterGoalDays: Int = 0
    var sleepGoalDays: Int = 0
    var mealsEaten: Int = 0
    var weightLostKg: Double = 0
    var measurementsLogged: Int = 0
    var photosAdded: Int = 0
    var programDaysCompleted: Int = 0
    var perfectDays: Int = 0
    var achievementXP: Int = 0
}

struct LevelInfo: Hashable, Sendable {
    let level: Int
    let title: String
    let totalXP: Int
    let xpIntoLevel: Int
    let xpForNextLevel: Int

    var progress: Double {
        guard xpForNextLevel > 0 else { return 1 }
        return min(Double(xpIntoLevel) / Double(xpForNextLevel), 1)
    }
}

/// Shown with confetti when something worth celebrating happens.
struct Celebration: Identifiable, Equatable, Sendable {
    let id = UUID()
    let title: String
    let message: String
    let symbol: String
}
