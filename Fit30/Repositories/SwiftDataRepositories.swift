//
//  SwiftDataRepositories.swift
//  Fit30
//
//  SwiftData implementations of the repository protocols. All work happens on
//  the main context (main actor); data sets are small and fully offline.
//

import Foundation
import SwiftData

@MainActor
class SwiftDataRepository {
    let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func fetch<T: PersistentModel>(_ descriptor: FetchDescriptor<T>) -> [T] {
        do {
            return try context.fetch(descriptor)
        } catch {
            Log.persistence.error("Fetch \(String(describing: T.self), privacy: .public) failed: \(error.localizedDescription, privacy: .public)")
            return []
        }
    }

    func save() {
        guard context.hasChanges else { return }
        do {
            try context.save()
        } catch {
            Log.persistence.error("Save failed: \(error.localizedDescription, privacy: .public)")
        }
    }
}

// MARK: - Profile

@MainActor
final class SwiftDataProfileRepository: SwiftDataRepository, ProfileRepository {
    func profile() -> UserProfile {
        var descriptor = FetchDescriptor<UserProfile>(sortBy: [SortDescriptor(\.createdAt)])
        descriptor.fetchLimit = 1
        if let existing = fetch(descriptor).first { return existing }

        // Default Fit30 profile from the brief. The program starts on the Monday
        // of the current week so the split lines up with the weekday.
        let profile = UserProfile(programStartDate: Date.now.startOfWeekMonday())
        context.insert(profile)
        save()
        return profile
    }
}

// MARK: - Workouts

@MainActor
final class SwiftDataWorkoutLogRepository: SwiftDataRepository, WorkoutLogRepository {
    func log(forDay dayNumber: Int) -> WorkoutLog? {
        var descriptor = FetchDescriptor<WorkoutLog>(predicate: StorePredicates.workoutLog(day: dayNumber))
        descriptor.fetchLimit = 1
        return fetch(descriptor).first
    }

    func logs(in interval: DateInterval) -> [WorkoutLog] {
        fetch(FetchDescriptor<WorkoutLog>(
            predicate: StorePredicates.workoutLogs(from: interval.start, to: interval.end),
            sortBy: [SortDescriptor(\.date)]
        ))
    }

    func allLogs() -> [WorkoutLog] {
        fetch(FetchDescriptor<WorkoutLog>(sortBy: [SortDescriptor(\.date)]))
    }

    func startOrResume(day: WorkoutDay, kneeMode: Bool) -> WorkoutLog {
        if let existing = log(forDay: day.dayNumber) {
            if existing.startedAt == nil { existing.startedAt = .now }
            save()
            return existing
        }
        let log = WorkoutLog(dayNumber: day.dayNumber, date: day.date, focus: day.focus, usedKneeMode: kneeMode)
        log.startedAt = .now
        context.insert(log)
        for prescription in day.exercises {
            let exercise = ExerciseLog(prescription: prescription)
            context.insert(exercise)
            exercise.workout = log
        }
        save()
        return log
    }

    func addExercise(_ prescription: ExercisePrescription, to log: WorkoutLog) -> ExerciseLog {
        let exercise = ExerciseLog(prescription: prescription)
        context.insert(exercise)
        exercise.workout = log
        save()
        return exercise
    }

    func complete(_ log: WorkoutLog, at date: Date, calories: Int, averageHeartRate: Double?) {
        log.isCompleted = true
        log.completedAt = date
        if let started = log.startedAt {
            log.durationSeconds = max(Int(date.timeIntervalSince(started)), log.durationSeconds)
        }
        log.caloriesBurned = calories
        if let averageHeartRate { log.averageHeartRate = averageHeartRate }
        save()
    }

    func reset(_ log: WorkoutLog) {
        log.isCompleted = false
        log.completedAt = nil
        log.durationSeconds = 0
        log.caloriesBurned = 0
        for exercise in log.exercises {
            exercise.isCompleted = false
            exercise.completedAt = nil
            exercise.feel = nil
            exercise.sets = exercise.sets.map { set in
                var copy = set
                copy.isDone = false
                return copy
            }
        }
        save()
    }

    func performanceHistory(limit: Int = 200) -> [ExercisePerformance] {
        allLogs()
            .reversed()
            .flatMap { log -> [ExercisePerformance] in
                let completed = log.exercises.filter(\.isCompleted).map { $0.performance(on: $0.completedAt ?? log.date) }
                let painEvents = log.exercises.compactMap(\.painEvent)
                return completed + painEvents
            }
            .sorted { $0.date > $1.date }
            .prefix(limit)
            .map { $0 }
    }
}

// MARK: - Meals

@MainActor
final class SwiftDataMealLogRepository: SwiftDataRepository, MealLogRepository {
    func logs(on date: Date) -> [MealLog] {
        fetch(FetchDescriptor<MealLog>(predicate: StorePredicates.mealLogs(on: date.startOfDay)))
    }

    func logs(in interval: DateInterval) -> [MealLog] {
        fetch(FetchDescriptor<MealLog>(
            predicate: StorePredicates.mealLogs(from: interval.start, to: interval.end),
            sortBy: [SortDescriptor(\.date)]
        ))
    }

    private func existing(type: MealType, date: Date) -> MealLog? {
        logs(on: date).first { $0.mealTypeRaw == type.rawValue }
    }

    func setEaten(_ eaten: Bool, meal: Meal, plannedMealID: String, dayNumber: Int, date: Date) -> MealLog {
        let log = existing(type: meal.type, date: date) ?? {
            let created = MealLog(date: date, dayNumber: dayNumber, meal: meal, plannedMealID: plannedMealID)
            context.insert(created)
            return created
        }()
        log.apply(meal)
        log.isEaten = eaten
        log.eatenAt = eaten ? .now : nil
        save()
        return log
    }

    func swap(to meal: Meal, plannedMealID: String, dayNumber: Int, date: Date) -> MealLog {
        let log = existing(type: meal.type, date: date) ?? {
            let created = MealLog(date: date, dayNumber: dayNumber, meal: meal, plannedMealID: plannedMealID)
            context.insert(created)
            return created
        }()
        log.apply(meal)
        save()
        return log
    }

    func resetSwap(type: MealType, date: Date) {
        guard let log = existing(type: type, date: date) else { return }
        if log.isEaten {
            if let planned = MealLibrary.meal(id: log.plannedMealID) { log.apply(planned) }
        } else {
            context.delete(log)
        }
        save()
    }

    func favoriteMealIDs() -> Set<String> {
        Set(fetch(FetchDescriptor<FavoriteMeal>()).map(\.mealID))
    }

    func toggleFavorite(mealID: String) -> Bool {
        let matches = fetch(FetchDescriptor<FavoriteMeal>(predicate: StorePredicates.favorite(mealID: mealID)))
        if matches.isEmpty {
            context.insert(FavoriteMeal(mealID: mealID))
            save()
            return true
        }
        matches.forEach(context.delete)
        save()
        return false
    }
}

// MARK: - Water

@MainActor
final class SwiftDataWaterRepository: SwiftDataRepository, WaterRepository {
    func entries(on date: Date) -> [WaterEntry] {
        fetch(FetchDescriptor<WaterEntry>(
            predicate: StorePredicates.waterEntries(from: date.startOfDay, to: date.endOfDay),
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        ))
    }

    func total(on date: Date) -> Int {
        entries(on: date).reduce(0) { $0 + $1.amountMl }
    }

    func dailyTotals(in interval: DateInterval) -> [Date: Int] {
        let entries = fetch(FetchDescriptor<WaterEntry>(predicate: StorePredicates.waterEntries(from: interval.start, to: interval.end)))
        return Dictionary(grouping: entries) { $0.date.startOfDay }
            .mapValues { $0.reduce(0) { $0 + $1.amountMl } }
    }

    func add(_ amountMl: Int, at date: Date, source: String) -> WaterEntry {
        let entry = WaterEntry(date: date, amountMl: amountMl, source: source)
        context.insert(entry)
        save()
        return entry
    }

    func delete(_ entry: WaterEntry) {
        context.delete(entry)
        save()
    }
}

// MARK: - Sleep

@MainActor
final class SwiftDataSleepRepository: SwiftDataRepository, SleepRepository {
    func entry(forWakeDay day: Date) -> SleepEntry? {
        var descriptor = FetchDescriptor<SleepEntry>(predicate: StorePredicates.sleepEntry(day: day.startOfDay))
        descriptor.fetchLimit = 1
        return fetch(descriptor).first
    }

    func entries(in interval: DateInterval) -> [SleepEntry] {
        fetch(FetchDescriptor<SleepEntry>(
            predicate: StorePredicates.sleepEntries(from: interval.start, to: interval.end),
            sortBy: [SortDescriptor(\.day)]
        ))
    }

    func upsert(bedtime: Date, wakeTime: Date, quality: Int, score: Int, source: String) -> SleepEntry {
        if let existing = entry(forWakeDay: wakeTime) {
            existing.bedtime = bedtime
            existing.wakeTime = wakeTime
            existing.quality = quality
            existing.score = score
            existing.source = source
            save()
            return existing
        }
        let entry = SleepEntry(bedtime: bedtime, wakeTime: wakeTime, quality: quality, score: score, source: source)
        context.insert(entry)
        save()
        return entry
    }

    func delete(_ entry: SleepEntry) {
        context.delete(entry)
        save()
    }
}

// MARK: - Measurements & photos

@MainActor
final class SwiftDataMeasurementRepository: SwiftDataRepository, MeasurementRepository {
    func all() -> [BodyMeasurement] {
        fetch(FetchDescriptor<BodyMeasurement>(sortBy: [SortDescriptor(\.date)]))
    }

    func latest() -> BodyMeasurement? {
        var descriptor = FetchDescriptor<BodyMeasurement>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        descriptor.fetchLimit = 1
        return fetch(descriptor).first
    }

    func latestValue(for metric: BodyMetric) -> Double? {
        all().reversed().lazy.compactMap { $0.value(for: metric) }.first
    }

    func measurements(in interval: DateInterval) -> [BodyMeasurement] {
        fetch(FetchDescriptor<BodyMeasurement>(
            predicate: StorePredicates.measurements(from: interval.start, to: interval.end),
            sortBy: [SortDescriptor(\.date)]
        ))
    }

    func add(_ measurement: BodyMeasurement) {
        context.insert(measurement)
        save()
    }

    func delete(_ measurement: BodyMeasurement) {
        context.delete(measurement)
        save()
    }

    func photos() -> [ProgressPhoto] {
        fetch(FetchDescriptor<ProgressPhoto>(sortBy: [SortDescriptor(\.date, order: .reverse)]))
    }

    func addPhoto(_ photo: ProgressPhoto) {
        context.insert(photo)
        save()
    }

    func deletePhoto(_ photo: ProgressPhoto) {
        context.delete(photo)
        save()
    }
}

// MARK: - Achievements

@MainActor
final class SwiftDataAchievementRepository: SwiftDataRepository, AchievementRepository {
    func unlocked() -> [UnlockedAchievement] {
        fetch(FetchDescriptor<UnlockedAchievement>(sortBy: [SortDescriptor(\.unlockedAt, order: .reverse)]))
    }

    func unlockedIDs() -> Set<String> {
        Set(unlocked().map(\.achievementID))
    }

    func unlock(_ id: String, at date: Date) {
        guard fetch(FetchDescriptor<UnlockedAchievement>(predicate: StorePredicates.achievement(id: id))).isEmpty else { return }
        context.insert(UnlockedAchievement(achievementID: id, unlockedAt: date))
        save()
    }
}
