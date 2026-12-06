//
//  Repositories.swift
//  Fit30
//
//  Repository protocols. View models depend on these abstractions; the
//  SwiftData implementations live in SwiftData*Repository.swift.
//

import Foundation

@MainActor
protocol ProfileRepository: AnyObject {
    /// Returns the single profile, creating the default Fit30 profile on first launch.
    func profile() -> UserProfile
    func save()
}

@MainActor
protocol WorkoutLogRepository: AnyObject {
    func log(forDay dayNumber: Int) -> WorkoutLog?
    func logs(in interval: DateInterval) -> [WorkoutLog]
    func allLogs() -> [WorkoutLog]
    /// Returns the existing log for the day or creates one from the prescriptions.
    func startOrResume(day: WorkoutDay, kneeMode: Bool) -> WorkoutLog
    func addExercise(_ prescription: ExercisePrescription, to log: WorkoutLog) -> ExerciseLog
    func complete(_ log: WorkoutLog, at date: Date, calories: Int, averageHeartRate: Double?)
    func reset(_ log: WorkoutLog)
    func performanceHistory(limit: Int) -> [ExercisePerformance]
    func save()
}

@MainActor
protocol MealLogRepository: AnyObject {
    func logs(on date: Date) -> [MealLog]
    func logs(in interval: DateInterval) -> [MealLog]
    /// Marks a meal slot eaten/uneaten, creating the log if needed.
    @discardableResult
    func setEaten(_ eaten: Bool, meal: Meal, plannedMealID: String, dayNumber: Int, date: Date) -> MealLog
    /// Replaces the meal in a slot for a specific date.
    @discardableResult
    func swap(to meal: Meal, plannedMealID: String, dayNumber: Int, date: Date) -> MealLog
    func resetSwap(type: MealType, date: Date)
    func favoriteMealIDs() -> Set<String>
    func toggleFavorite(mealID: String) -> Bool
}

@MainActor
protocol WaterRepository: AnyObject {
    func entries(on date: Date) -> [WaterEntry]
    func total(on date: Date) -> Int
    func dailyTotals(in interval: DateInterval) -> [Date: Int]
    @discardableResult
    func add(_ amountMl: Int, at date: Date, source: String) -> WaterEntry
    func delete(_ entry: WaterEntry)
}

@MainActor
protocol SleepRepository: AnyObject {
    func entry(forWakeDay day: Date) -> SleepEntry?
    func entries(in interval: DateInterval) -> [SleepEntry]
    @discardableResult
    func upsert(bedtime: Date, wakeTime: Date, quality: Int, score: Int, source: String) -> SleepEntry
    func delete(_ entry: SleepEntry)
}

@MainActor
protocol MeasurementRepository: AnyObject {
    func all() -> [BodyMeasurement]
    func latest() -> BodyMeasurement?
    func latestValue(for metric: BodyMetric) -> Double?
    func measurements(in interval: DateInterval) -> [BodyMeasurement]
    func add(_ measurement: BodyMeasurement)
    func delete(_ measurement: BodyMeasurement)
    func photos() -> [ProgressPhoto]
    func addPhoto(_ photo: ProgressPhoto)
    func deletePhoto(_ photo: ProgressPhoto)
    func save()
}

@MainActor
protocol AchievementRepository: AnyObject {
    func unlocked() -> [UnlockedAchievement]
    func unlockedIDs() -> Set<String>
    func unlock(_ id: String, at date: Date)
}
