//
//  ProfileViewModel.swift
//  Fit30
//

import Foundation
import Observation

@MainActor
@Observable
final class ProfileViewModel {
    let container: AppContainer
    let profile: UserProfile

    var reminders: ReminderSettings
    var notificationsAuthorized = false
    var healthMessage: String?
    var weightEntry: Double?
    var showWeightSaved = 0

    init(container: AppContainer) {
        self.container = container
        self.profile = container.profile
        self.reminders = container.profile.reminderSettings
    }

    func load() async {
        reminders = profile.reminderSettings
        weightEntry = profile.currentWeightKg
        notificationsAuthorized = await container.notifications.isAuthorized()
    }

    // MARK: Derived

    var bmi: Double { profile.bmi }
    var bmiCategory: String { BodyMath.bmiCategory(profile.bmi) }

    var bmr: Int {
        Int(BodyMath.bmr(gender: profile.gender, weightKg: profile.currentWeightKg, heightCm: profile.heightCm, age: profile.age).rounded())
    }

    /// Maintenance estimate for "moderately active" (BMR × 1.55).
    var maintenanceCalories: Int { Int(Double(bmr) * 1.55) }

    var weeksToTarget: Int { max(Int((profile.targetDate.timeIntervalSinceNow / (7 * 86_400)).rounded()), 0) }

    var requiredWeeklyLossKg: Double {
        let remaining = max(profile.currentWeightKg - profile.goalWeightKg, 0)
        guard weeksToTarget > 0 else { return remaining }
        return remaining / Double(weeksToTarget)
    }

    /// Losing more than ~1% of body weight per week risks muscle loss.
    var isTargetAggressive: Bool { requiredWeeklyLossKg > profile.currentWeightKg * 0.01 }

    var programEndDate: Date { container.date(forDay: WorkoutProgramService.totalDays) }

    // MARK: Actions

    func save() {
        profile.updatedAt = .now
        container.profileRepository.save()
        container.notifyDataChanged()
    }

    func logWeight() {
        guard let kg = weightEntry, kg > 30, kg < 300 else { return }
        profile.currentWeightKg = kg
        container.measurementRepository.add(BodyMeasurement(date: .now, weightKg: kg))
        if profile.healthKitEnabled {
            let health = container.health
            Task { try? await health.saveWeight(kg, date: .now) }
        }
        save()
        container.evaluateProgress()
        showWeightSaved += 1
    }

    func toggleEquipment(_ equipment: Equipment, isOn: Bool) {
        var set = profile.equipment
        if isOn { set.insert(equipment) } else { set.remove(equipment) }
        profile.equipment = set
        save()
    }

    func toggleCondition(_ condition: MedicalCondition, isOn: Bool) {
        var set = profile.medicalConditions
        if isOn { set.insert(condition) } else { set.remove(condition) }
        profile.medicalConditions = set
        save()
    }

    func resetCalorieAdjustment() {
        profile.calorieAdjustment = 0
        save()
    }

    func setHealthKit(enabled: Bool) async {
        guard enabled else {
            profile.healthKitEnabled = false
            save()
            return
        }
        guard container.health.isAvailable else {
            healthMessage = "Apple Health is not available on this device."
            profile.healthKitEnabled = false
            return
        }
        do {
            try await container.health.requestAuthorization()
            profile.healthKitEnabled = true
            healthMessage = "Connected. Workouts, weight, water, meals and sleep will sync to Apple Health."
            save()
            await container.refreshHealth()
        } catch {
            profile.healthKitEnabled = false
            healthMessage = error.localizedDescription
        }
    }

    func requestNotifications() async {
        notificationsAuthorized = await container.notifications.requestAuthorization()
        if notificationsAuthorized { saveReminders() }
    }

    func saveReminders() {
        profile.reminderSettings = reminders
        save()
        container.rescheduleNotifications()
    }

    func restartProgram(from date: Date) {
        profile.programStartDate = date.startOfDay
        save()
        container.rescheduleNotifications()
    }

    func replayOnboarding() {
        profile.hasCompletedOnboarding = false
        save()
    }
}
