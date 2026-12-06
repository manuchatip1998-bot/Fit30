//
//  HealthKitService.swift
//  Fit30
//
//  Apple Health integration: workouts, weight, steps, active calories,
//  sleep, heart rate, water and dietary macros. Every call degrades
//  gracefully when Health data is unavailable or permission is denied.
//

import Foundation
import HealthKit

struct SleepSample: Hashable, Sendable {
    let start: Date
    let end: Date
    /// Time actually asleep (core + deep + REM + unspecified).
    let asleepDuration: TimeInterval
}

struct HealthSnapshot: Hashable, Sendable {
    var steps: Int = 0
    var activeEnergyKcal: Double = 0
    var latestHeartRate: Double?
    var restingHeartRate: Double?
}

enum HealthKitError: LocalizedError {
    case unavailable

    var errorDescription: String? {
        switch self {
        case .unavailable: "Health data is not available on this device."
        }
    }
}

protocol HealthKitServicing: AnyObject, Sendable {
    var isAvailable: Bool { get }
    func requestAuthorization() async throws
    func todaySnapshot() async -> HealthSnapshot
    func dailySteps(days: Int) async -> [Date: Int]
    func lastNightSleep() async -> SleepSample?
    func latestWeight() async -> WeightPoint?
    func saveWeight(_ kg: Double, date: Date) async throws
    func saveWater(ml: Int, date: Date) async throws
    func saveMeal(calories: Int, protein: Double, carbs: Double, fat: Double, date: Date) async throws
    func saveWorkout(focus: WorkoutFocus, start: Date, end: Date, calories: Double) async throws
    func saveSleep(bedtime: Date, wakeTime: Date) async throws
}

final class HealthKitService: HealthKitServicing, @unchecked Sendable {
    private let store = HKHealthStore()

    var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }

    private var readTypes: Set<HKObjectType> {
        [
            HKQuantityType(.stepCount),
            HKQuantityType(.activeEnergyBurned),
            HKQuantityType(.heartRate),
            HKQuantityType(.restingHeartRate),
            HKQuantityType(.bodyMass),
            HKQuantityType(.bodyFatPercentage),
            HKQuantityType(.waistCircumference),
            HKCategoryType(.sleepAnalysis),
            HKObjectType.workoutType()
        ]
    }

    private var shareTypes: Set<HKSampleType> {
        [
            HKQuantityType(.bodyMass),
            HKQuantityType(.dietaryWater),
            HKQuantityType(.dietaryEnergyConsumed),
            HKQuantityType(.dietaryProtein),
            HKQuantityType(.dietaryCarbohydrates),
            HKQuantityType(.dietaryFatTotal),
            HKQuantityType(.activeEnergyBurned),
            HKCategoryType(.sleepAnalysis),
            HKObjectType.workoutType()
        ]
    }

    func requestAuthorization() async throws {
        guard isAvailable else { throw HealthKitError.unavailable }
        try await store.requestAuthorization(toShare: shareTypes, read: readTypes)
    }

    // MARK: Reads

    func todaySnapshot() async -> HealthSnapshot {
        guard isAvailable else { return HealthSnapshot() }
        let start = Date.now.startOfDay
        async let steps = sum(.stepCount, unit: .count(), from: start, to: .now)
        async let energy = sum(.activeEnergyBurned, unit: .kilocalorie(), from: start, to: .now)
        async let heartRate = latest(.heartRate, unit: HKUnit.count().unitDivided(by: .minute()))
        async let resting = latest(.restingHeartRate, unit: HKUnit.count().unitDivided(by: .minute()))
        return await HealthSnapshot(
            steps: Int(steps),
            activeEnergyKcal: energy,
            latestHeartRate: heartRate?.value,
            restingHeartRate: resting?.value
        )
    }

    func dailySteps(days: Int) async -> [Date: Int] {
        guard isAvailable, days > 0 else { return [:] }
        let end = Date.now.endOfDay
        let start = end.adding(days: -days)
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end)
        let descriptor = HKStatisticsCollectionQueryDescriptor(
            predicate: HKSamplePredicate.quantitySample(type: HKQuantityType(.stepCount), predicate: predicate),
            options: .cumulativeSum,
            anchorDate: start,
            intervalComponents: DateComponents(day: 1)
        )
        do {
            let collection = try await descriptor.result(for: store)
            var result: [Date: Int] = [:]
            collection.enumerateStatistics(from: start, to: end) { statistics, _ in
                let value = statistics.sumQuantity()?.doubleValue(for: .count()) ?? 0
                result[statistics.startDate.startOfDay] = Int(value)
            }
            return result
        } catch {
            Log.health.error("Step history failed: \(error.localizedDescription, privacy: .public)")
            return [:]
        }
    }

    func lastNightSleep() async -> SleepSample? {
        guard isAvailable else { return nil }
        let end = Date.now
        let start = end.addingTimeInterval(-24 * 3600)
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end)
        let descriptor = HKSampleQueryDescriptor(
            predicates: [.categorySample(type: HKCategoryType(.sleepAnalysis), predicate: predicate)],
            sortDescriptors: [SortDescriptor(\.startDate)]
        )
        do {
            let samples = try await descriptor.result(for: store)
            let asleepValues: Set<Int> = [
                HKCategoryValueSleepAnalysis.asleepUnspecified.rawValue,
                HKCategoryValueSleepAnalysis.asleepCore.rawValue,
                HKCategoryValueSleepAnalysis.asleepDeep.rawValue,
                HKCategoryValueSleepAnalysis.asleepREM.rawValue
            ]
            let asleep = samples.filter { asleepValues.contains($0.value) }
            guard let first = asleep.first, let last = asleep.max(by: { $0.endDate < $1.endDate }) else { return nil }
            let duration = asleep.reduce(0) { $0 + $1.endDate.timeIntervalSince($1.startDate) }
            return SleepSample(start: first.startDate, end: last.endDate, asleepDuration: duration)
        } catch {
            Log.health.error("Sleep query failed: \(error.localizedDescription, privacy: .public)")
            return nil
        }
    }

    func latestWeight() async -> WeightPoint? {
        guard let sample = await latest(.bodyMass, unit: .gramUnit(with: .kilo)) else { return nil }
        return WeightPoint(date: sample.date, kg: sample.value)
    }

    // MARK: Writes

    func saveWeight(_ kg: Double, date: Date) async throws {
        try await saveQuantity(.bodyMass, value: kg, unit: .gramUnit(with: .kilo), date: date)
    }

    func saveWater(ml: Int, date: Date) async throws {
        try await saveQuantity(.dietaryWater, value: Double(ml), unit: .literUnit(with: .milli), date: date)
    }

    func saveMeal(calories: Int, protein: Double, carbs: Double, fat: Double, date: Date) async throws {
        guard isAvailable else { throw HealthKitError.unavailable }
        let samples = [
            HKQuantitySample(type: HKQuantityType(.dietaryEnergyConsumed), quantity: HKQuantity(unit: .kilocalorie(), doubleValue: Double(calories)), start: date, end: date),
            HKQuantitySample(type: HKQuantityType(.dietaryProtein), quantity: HKQuantity(unit: .gram(), doubleValue: protein), start: date, end: date),
            HKQuantitySample(type: HKQuantityType(.dietaryCarbohydrates), quantity: HKQuantity(unit: .gram(), doubleValue: carbs), start: date, end: date),
            HKQuantitySample(type: HKQuantityType(.dietaryFatTotal), quantity: HKQuantity(unit: .gram(), doubleValue: fat), start: date, end: date)
        ]
        try await store.save(samples)
    }

    func saveWorkout(focus: WorkoutFocus, start: Date, end: Date, calories: Double) async throws {
        guard isAvailable else { throw HealthKitError.unavailable }
        let configuration = HKWorkoutConfiguration()
        configuration.activityType = Self.activityType(for: focus)
        configuration.locationType = .indoor
        let builder = HKWorkoutBuilder(healthStore: store, configuration: configuration, device: .local())
        try await builder.beginCollection(at: start)
        if calories > 0 {
            let energy = HKQuantitySample(
                type: HKQuantityType(.activeEnergyBurned),
                quantity: HKQuantity(unit: .kilocalorie(), doubleValue: calories),
                start: start,
                end: end
            )
            try await builder.addSamples([energy])
        }
        try await builder.endCollection(at: end)
        _ = try await builder.finishWorkout()
    }

    func saveSleep(bedtime: Date, wakeTime: Date) async throws {
        guard isAvailable else { throw HealthKitError.unavailable }
        let sample = HKCategorySample(
            type: HKCategoryType(.sleepAnalysis),
            value: HKCategoryValueSleepAnalysis.asleepUnspecified.rawValue,
            start: bedtime,
            end: wakeTime
        )
        try await store.save(sample)
    }

    // MARK: Helpers

    static func activityType(for focus: WorkoutFocus) -> HKWorkoutActivityType {
        switch focus {
        case .push, .pull, .upper, .legs: .traditionalStrengthTraining
        case .fullBody: .functionalStrengthTraining
        case .cardio: .mixedCardio
        case .recovery: .flexibility
        }
    }

    private func saveQuantity(_ identifier: HKQuantityTypeIdentifier, value: Double, unit: HKUnit, date: Date) async throws {
        guard isAvailable else { throw HealthKitError.unavailable }
        let sample = HKQuantitySample(
            type: HKQuantityType(identifier),
            quantity: HKQuantity(unit: unit, doubleValue: value),
            start: date,
            end: date
        )
        try await store.save(sample)
    }

    private func sum(_ identifier: HKQuantityTypeIdentifier, unit: HKUnit, from start: Date, to end: Date) async -> Double {
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end)
        let descriptor = HKStatisticsQueryDescriptor(
            predicate: HKSamplePredicate.quantitySample(type: HKQuantityType(identifier), predicate: predicate),
            options: .cumulativeSum
        )
        do {
            return try await descriptor.result(for: store)?.sumQuantity()?.doubleValue(for: unit) ?? 0
        } catch {
            Log.health.debug("Sum query failed for \(identifier.rawValue, privacy: .public): \(error.localizedDescription, privacy: .public)")
            return 0
        }
    }

    private func latest(_ identifier: HKQuantityTypeIdentifier, unit: HKUnit) async -> (value: Double, date: Date)? {
        let descriptor = HKSampleQueryDescriptor(
            predicates: [.quantitySample(type: HKQuantityType(identifier))],
            sortDescriptors: [SortDescriptor(\.endDate, order: .reverse)],
            limit: 1
        )
        do {
            guard let sample = try await descriptor.result(for: store).first else { return nil }
            return (sample.quantity.doubleValue(for: unit), sample.endDate)
        } catch {
            Log.health.debug("Latest query failed for \(identifier.rawValue, privacy: .public): \(error.localizedDescription, privacy: .public)")
            return nil
        }
    }
}

/// Preview / simulator stand-in with realistic values.
final class MockHealthKitService: HealthKitServicing, @unchecked Sendable {
    var isAvailable: Bool { true }

    func requestAuthorization() async throws {}

    func todaySnapshot() async -> HealthSnapshot {
        HealthSnapshot(steps: 6_420, activeEnergyKcal: 412, latestHeartRate: 78, restingHeartRate: 64)
    }

    func dailySteps(days: Int) async -> [Date: Int] {
        Dictionary(uniqueKeysWithValues: (0..<max(days, 0)).map { offset in
            (Date.now.startOfDay.adding(days: -offset), 5_500 + (offset * 731) % 4_500)
        })
    }

    func lastNightSleep() async -> SleepSample? {
        let wake = Date.now.startOfDay.addingTimeInterval(6.5 * 3600)
        let bed = wake.addingTimeInterval(-7.4 * 3600)
        return SleepSample(start: bed, end: wake, asleepDuration: 7.1 * 3600)
    }

    func latestWeight() async -> WeightPoint? { WeightPoint(date: .now, kg: 93.4) }
    func saveWeight(_ kg: Double, date: Date) async throws {}
    func saveWater(ml: Int, date: Date) async throws {}
    func saveMeal(calories: Int, protein: Double, carbs: Double, fat: Double, date: Date) async throws {}
    func saveWorkout(focus: WorkoutFocus, start: Date, end: Date, calories: Double) async throws {}
    func saveSleep(bedtime: Date, wakeTime: Date) async throws {}
}
