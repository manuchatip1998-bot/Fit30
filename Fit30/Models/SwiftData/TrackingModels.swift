//
//  TrackingModels.swift
//  Fit30
//
//  SwiftData models for meals, water, sleep, body measurements, photos
//  and achievements.
//

import Foundation
import SwiftData

/// A per-day record for one meal slot. Created when the user eats or swaps a meal.
@Model
final class MealLog {
    /// Start of the calendar day.
    var date: Date
    var dayNumber: Int
    var mealTypeRaw: String
    /// The meal currently assigned to this slot (planned or swapped).
    var mealID: String
    var plannedMealID: String
    var isEaten: Bool
    var eatenAt: Date?
    // Macro snapshot so history survives library changes.
    var calories: Int
    var protein: Double
    var carbs: Double
    var fat: Double

    init(date: Date, dayNumber: Int, meal: Meal, plannedMealID: String) {
        self.date = Calendar.current.startOfDay(for: date)
        self.dayNumber = dayNumber
        self.mealTypeRaw = meal.type.rawValue
        self.mealID = meal.id
        self.plannedMealID = plannedMealID
        self.isEaten = false
        self.eatenAt = nil
        self.calories = meal.calories
        self.protein = meal.protein
        self.carbs = meal.carbs
        self.fat = meal.fat
    }

    var mealType: MealType { MealType(rawValue: mealTypeRaw) ?? .snack }
    var isSwapped: Bool { mealID != plannedMealID }

    func apply(_ meal: Meal) {
        mealID = meal.id
        calories = meal.calories
        protein = meal.protein
        carbs = meal.carbs
        fat = meal.fat
    }
}

@Model
final class FavoriteMeal {
    var mealID: String
    var addedAt: Date

    init(mealID: String, addedAt: Date = .now) {
        self.mealID = mealID
        self.addedAt = addedAt
    }
}

@Model
final class WaterEntry {
    var date: Date
    var amountMl: Int
    /// "app", "watch", "widget", "notification", "health".
    var source: String

    init(date: Date = .now, amountMl: Int, source: String = "app") {
        self.date = date
        self.amountMl = amountMl
        self.source = source
    }
}

@Model
final class SleepEntry {
    /// Start of the day the user woke up.
    var day: Date
    var bedtime: Date
    var wakeTime: Date
    /// Self-rated quality 1…5.
    var quality: Int
    var score: Int
    var source: String
    var notes: String

    init(bedtime: Date, wakeTime: Date, quality: Int = 3, score: Int = 0, source: String = "app", notes: String = "") {
        self.day = Calendar.current.startOfDay(for: wakeTime)
        self.bedtime = bedtime
        self.wakeTime = wakeTime
        self.quality = quality
        self.score = score
        self.source = source
        self.notes = notes
    }

    var duration: TimeInterval { max(wakeTime.timeIntervalSince(bedtime), 0) }
    var hours: Double { duration / 3600 }
}

@Model
final class BodyMeasurement {
    var date: Date
    var weightKg: Double?
    var bodyFatPercent: Double?
    var waistCm: Double?
    var chestCm: Double?
    var armCm: Double?
    var thighCm: Double?
    var hipCm: Double?
    var neckCm: Double?
    var note: String

    init(
        date: Date = .now,
        weightKg: Double? = nil,
        bodyFatPercent: Double? = nil,
        waistCm: Double? = nil,
        chestCm: Double? = nil,
        armCm: Double? = nil,
        thighCm: Double? = nil,
        hipCm: Double? = nil,
        neckCm: Double? = nil,
        note: String = ""
    ) {
        self.date = date
        self.weightKg = weightKg
        self.bodyFatPercent = bodyFatPercent
        self.waistCm = waistCm
        self.chestCm = chestCm
        self.armCm = armCm
        self.thighCm = thighCm
        self.hipCm = hipCm
        self.neckCm = neckCm
        self.note = note
    }

    func value(for metric: BodyMetric) -> Double? {
        switch metric {
        case .weight: weightKg
        case .bodyFat: bodyFatPercent
        case .waist: waistCm
        case .chest: chestCm
        case .arm: armCm
        case .thigh: thighCm
        case .hip: hipCm
        case .neck: neckCm
        }
    }
}

/// Every tracked body metric (BMI is derived from weight + height).
enum BodyMetric: String, CaseIterable, Identifiable, Sendable {
    case weight, bodyFat, waist, chest, arm, thigh, hip, neck

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .weight: "Weight"
        case .bodyFat: "Body Fat"
        case .waist: "Waist"
        case .chest: "Chest"
        case .arm: "Arm"
        case .thigh: "Thigh"
        case .hip: "Hip"
        case .neck: "Neck"
        }
    }

    var unit: String {
        switch self {
        case .weight: "kg"
        case .bodyFat: "%"
        default: "cm"
        }
    }

    var symbol: String {
        switch self {
        case .weight: "scalemass.fill"
        case .bodyFat: "percent"
        case .waist: "ruler.fill"
        case .chest: "figure.arms.open"
        case .arm: "dumbbell.fill"
        case .thigh: "figure.walk"
        case .hip: "figure.stand"
        case .neck: "person.bust.fill"
        }
    }

    /// `true` when a decrease is the desired direction.
    var lowerIsBetter: Bool {
        switch self {
        case .weight, .bodyFat, .waist, .hip, .neck: true
        case .chest, .arm, .thigh: false
        }
    }
}

@Model
final class ProgressPhoto {
    var date: Date
    var poseRaw: String
    var weekNumber: Int
    @Attribute(.externalStorage) var imageData: Data

    init(date: Date = .now, pose: PhotoPose, weekNumber: Int, imageData: Data) {
        self.date = date
        self.poseRaw = pose.rawValue
        self.weekNumber = weekNumber
        self.imageData = imageData
    }

    var pose: PhotoPose { PhotoPose(rawValue: poseRaw) ?? .front }
}

@Model
final class UnlockedAchievement {
    var achievementID: String
    var unlockedAt: Date

    init(achievementID: String, unlockedAt: Date = .now) {
        self.achievementID = achievementID
        self.unlockedAt = unlockedAt
    }
}
