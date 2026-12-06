//
//  UserProfile.swift
//  Fit30
//

import Foundation
import SwiftData

/// Reminder preferences, stored flat on `UserProfile` and exposed as a value type.
struct ReminderSettings: Codable, Equatable, Sendable {
    var workoutEnabled = true
    /// Minutes after midnight.
    var workoutMinutes = 18 * 60
    var mealsEnabled = true
    var waterEnabled = true
    var waterIntervalHours = 2
    var waterStartMinutes = 9 * 60
    var waterEndMinutes = 21 * 60
    var sleepEnabled = true
    /// Target bedtime in minutes after midnight (wind-down reminder fires 30 min earlier).
    var bedtimeMinutes = 22 * 60 + 30
    var weeklyReviewEnabled = true

    static let `default` = ReminderSettings()
}

@Model
final class UserProfile {
    var name: String
    var age: Int
    var genderRaw: String
    var heightCm: Double
    var startWeightKg: Double
    var currentWeightKg: Double
    var goalWeightKg: Double
    var startWaistCm: Double
    var goalWaistCm: Double
    var programStartDate: Date
    var targetDate: Date
    var equipmentRaw: [String]
    var medicalConditionsRaw: [String]

    var calorieTarget: Int
    var proteinTarget: Int
    var carbsTarget: Int
    var fatTarget: Int
    /// Applied by smart recommendations (negative = deficit increase).
    var calorieAdjustment: Int
    var waterGoalMl: Int
    var sleepGoalHours: Double
    var stepGoal: Int

    var kneePainMode: Bool
    var hasCompletedOnboarding: Bool
    var acknowledgedSupplementWarningAt: Date?
    var healthKitEnabled: Bool
    var lastCelebratedLevel: Int

    // Reminder settings (flattened for SwiftData)
    var reminderWorkoutEnabled: Bool
    var reminderWorkoutMinutes: Int
    var reminderMealsEnabled: Bool
    var reminderWaterEnabled: Bool
    var reminderWaterIntervalHours: Int
    var reminderWaterStartMinutes: Int
    var reminderWaterEndMinutes: Int
    var reminderSleepEnabled: Bool
    var reminderBedtimeMinutes: Int
    var reminderWeeklyReviewEnabled: Bool

    var createdAt: Date
    var updatedAt: Date

    init(
        name: String = "Athlete",
        age: Int = 28,
        gender: Gender = .male,
        heightCm: Double = 183,
        startWeightKg: Double = 95,
        goalWeightKg: Double = 75,
        startWaistCm: Double = 104,
        goalWaistCm: Double = 90,
        programStartDate: Date = .now,
        targetDate: Date = Calendar.current.date(byAdding: .month, value: 6, to: .now) ?? .now,
        equipment: [Equipment] = [.adjustableBench, .dumbbells, .pullUpBar, .yogaMat],
        medicalConditions: [MedicalCondition] = [.g6pdDeficiency, .kneeInjury],
        calorieTarget: Int = 2300,
        proteinTarget: Int = 180,
        carbsTarget: Int = 200,
        fatTarget: Int = 65,
        waterGoalMl: Int = 3750,
        sleepGoalHours: Double = 7.75,
        stepGoal: Int = 8000
    ) {
        self.name = name
        self.age = age
        self.genderRaw = gender.rawValue
        self.heightCm = heightCm
        self.startWeightKg = startWeightKg
        self.currentWeightKg = startWeightKg
        self.goalWeightKg = goalWeightKg
        self.startWaistCm = startWaistCm
        self.goalWaistCm = goalWaistCm
        self.programStartDate = Calendar.current.startOfDay(for: programStartDate)
        self.targetDate = targetDate
        self.equipmentRaw = equipment.map(\.rawValue)
        self.medicalConditionsRaw = medicalConditions.map(\.rawValue)
        self.calorieTarget = calorieTarget
        self.proteinTarget = proteinTarget
        self.carbsTarget = carbsTarget
        self.fatTarget = fatTarget
        self.calorieAdjustment = 0
        self.waterGoalMl = waterGoalMl
        self.sleepGoalHours = sleepGoalHours
        self.stepGoal = stepGoal
        self.kneePainMode = false
        self.hasCompletedOnboarding = false
        self.acknowledgedSupplementWarningAt = nil
        self.healthKitEnabled = false
        self.lastCelebratedLevel = 1

        let reminders = ReminderSettings.default
        self.reminderWorkoutEnabled = reminders.workoutEnabled
        self.reminderWorkoutMinutes = reminders.workoutMinutes
        self.reminderMealsEnabled = reminders.mealsEnabled
        self.reminderWaterEnabled = reminders.waterEnabled
        self.reminderWaterIntervalHours = reminders.waterIntervalHours
        self.reminderWaterStartMinutes = reminders.waterStartMinutes
        self.reminderWaterEndMinutes = reminders.waterEndMinutes
        self.reminderSleepEnabled = reminders.sleepEnabled
        self.reminderBedtimeMinutes = reminders.bedtimeMinutes
        self.reminderWeeklyReviewEnabled = reminders.weeklyReviewEnabled

        self.createdAt = .now
        self.updatedAt = .now
    }

    // MARK: Typed accessors

    var gender: Gender {
        get { Gender(rawValue: genderRaw) ?? .other }
        set { genderRaw = newValue.rawValue }
    }

    var equipment: Set<Equipment> {
        get { Set(equipmentRaw.compactMap(Equipment.init(rawValue:))).union([.bodyweight]) }
        set { equipmentRaw = newValue.subtracting([.bodyweight]).map(\.rawValue).sorted() }
    }

    var medicalConditions: Set<MedicalCondition> {
        get { Set(medicalConditionsRaw.compactMap(MedicalCondition.init(rawValue:))) }
        set { medicalConditionsRaw = newValue.map(\.rawValue).sorted() }
    }

    var hasG6PD: Bool { medicalConditions.contains(.g6pdDeficiency) }
    var hasKneeInjury: Bool { medicalConditions.contains(.kneeInjury) }

    var reminderSettings: ReminderSettings {
        get {
            ReminderSettings(
                workoutEnabled: reminderWorkoutEnabled,
                workoutMinutes: reminderWorkoutMinutes,
                mealsEnabled: reminderMealsEnabled,
                waterEnabled: reminderWaterEnabled,
                waterIntervalHours: reminderWaterIntervalHours,
                waterStartMinutes: reminderWaterStartMinutes,
                waterEndMinutes: reminderWaterEndMinutes,
                sleepEnabled: reminderSleepEnabled,
                bedtimeMinutes: reminderBedtimeMinutes,
                weeklyReviewEnabled: reminderWeeklyReviewEnabled
            )
        }
        set {
            reminderWorkoutEnabled = newValue.workoutEnabled
            reminderWorkoutMinutes = newValue.workoutMinutes
            reminderMealsEnabled = newValue.mealsEnabled
            reminderWaterEnabled = newValue.waterEnabled
            reminderWaterIntervalHours = newValue.waterIntervalHours
            reminderWaterStartMinutes = newValue.waterStartMinutes
            reminderWaterEndMinutes = newValue.waterEndMinutes
            reminderSleepEnabled = newValue.sleepEnabled
            reminderBedtimeMinutes = newValue.bedtimeMinutes
            reminderWeeklyReviewEnabled = newValue.weeklyReviewEnabled
        }
    }

    /// Calorie goal after smart-recommendation adjustments.
    var effectiveCalorieTarget: Int { calorieTarget + calorieAdjustment }

    var bmi: Double { BodyMath.bmi(weightKg: currentWeightKg, heightCm: heightCm) }

    var weightLostKg: Double { max(startWeightKg - currentWeightKg, 0) }

    var weightGoalProgress: Double {
        let total = startWeightKg - goalWeightKg
        guard total > 0 else { return 0 }
        return min(max((startWeightKg - currentWeightKg) / total, 0), 1)
    }
}
