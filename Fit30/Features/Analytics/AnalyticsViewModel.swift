//
//  AnalyticsViewModel.swift
//  Fit30
//
//  Aggregates logged data into chart series for the Analytics screen.
//

import Foundation
import Observation

enum AnalyticsRange: Int, CaseIterable, Identifiable, Sendable {
    case week = 7
    case month = 30
    case quarter = 90

    var id: Int { rawValue }
    var title: String { "\(rawValue)D" }
    var accessibilityName: String { "\(rawValue) days" }
}

struct AnalyticsPoint: Identifiable, Hashable {
    let date: Date
    let value: Double

    var id: Date { date }
}

struct AnalyticsStrengthPoint: Identifiable, Hashable {
    let exerciseName: String
    let date: Date
    let kg: Double

    var id: String { "\(exerciseName)-\(date.timeIntervalSince1970)" }
}

@MainActor
@Observable
final class AnalyticsViewModel {
    /// Lifts tracked in the strength-progress chart.
    static let strengthExerciseIDs = [
        "db_bench_press", "one_arm_db_row", "db_rdl", "seated_db_shoulder_press", "goblet_box_squat"
    ]

    @ObservationIgnored let container: AppContainer

    var range: AnalyticsRange = .month

    private(set) var weight: [AnalyticsPoint] = []
    private(set) var waist: [AnalyticsPoint] = []
    private(set) var protein: [AnalyticsPoint] = []
    private(set) var calories: [AnalyticsPoint] = []
    private(set) var water: [AnalyticsPoint] = []
    private(set) var sleep: [AnalyticsPoint] = []
    private(set) var volume: [AnalyticsPoint] = []
    private(set) var strength: [AnalyticsStrengthPoint] = []

    private(set) var proteinTarget: Double = 180
    private(set) var calorieTarget: Double = 2300
    private(set) var waterGoalLiters: Double = 3.75
    private(set) var sleepGoalHours: Double = 7.75
    private(set) var goalWeight: Double = 75
    private(set) var goalWaist: Double = 90
    private(set) var workoutsCompleted = 0

    init(container: AppContainer) {
        self.container = container
    }

    func load() {
        let profile = container.profile
        proteinTarget = Double(profile.proteinTarget)
        calorieTarget = Double(profile.effectiveCalorieTarget)
        waterGoalLiters = Double(profile.waterGoalMl) / 1000
        sleepGoalHours = profile.sleepGoalHours
        goalWeight = profile.goalWeightKg
        goalWaist = profile.goalWaistCm

        let interval = DateInterval.lastDays(range.rawValue)

        let measurements = container.measurementRepository.measurements(in: interval)
        weight = measurements.compactMap { m in m.weightKg.map { AnalyticsPoint(date: m.date, value: $0) } }
        waist = measurements.compactMap { m in m.waistCm.map { AnalyticsPoint(date: m.date, value: $0) } }

        let meals = Dictionary(grouping: container.mealRepository.logs(in: interval).filter(\.isEaten)) { $0.date.startOfDay }
        protein = meals
            .map { AnalyticsPoint(date: $0.key, value: $0.value.reduce(0) { $0 + $1.protein }) }
            .sorted { $0.date < $1.date }
        calories = meals
            .map { AnalyticsPoint(date: $0.key, value: Double($0.value.reduce(0) { $0 + $1.calories })) }
            .sorted { $0.date < $1.date }

        water = container.waterRepository.dailyTotals(in: interval)
            .map { AnalyticsPoint(date: $0.key, value: Double($0.value) / 1000) }
            .sorted { $0.date < $1.date }

        sleep = container.sleepRepository.entries(in: interval)
            .map { AnalyticsPoint(date: $0.day, value: $0.hours) }
            .sorted { $0.date < $1.date }

        let workouts = container.workoutRepository.logs(in: interval).filter(\.isCompleted)
        workoutsCompleted = workouts.count
        volume = workouts
            .filter { $0.totalVolumeKg > 0 }
            .map { AnalyticsPoint(date: $0.date, value: $0.totalVolumeKg) }
            .sorted { $0.date < $1.date }

        let tracked = Set(Self.strengthExerciseIDs)
        strength = workouts
            .flatMap { log in
                log.exercises
                    .filter { tracked.contains($0.exerciseID) }
                    .compactMap { exercise in
                        exercise.topWeightKg.map {
                            AnalyticsStrengthPoint(
                                exerciseName: ExerciseLibrary.exercise(id: exercise.exerciseID)?.name ?? exercise.exerciseName,
                                date: log.date,
                                kg: $0
                            )
                        }
                    }
            }
            .sorted { $0.date < $1.date }
    }

    // MARK: Summaries

    var averageProtein: Double? { Self.average(protein.map(\.value)) }
    var averageCalories: Double? { Self.average(calories.map(\.value)) }
    var averageWater: Double? { Self.average(water.map(\.value)) }
    var averageSleep: Double? { Self.average(sleep.map(\.value)) }
    var totalVolume: Double { volume.reduce(0) { $0 + $1.value } }

    var weightChange: Double? {
        guard let first = weight.first, let last = weight.last, weight.count > 1 else { return nil }
        return last.value - first.value
    }

    var waistChange: Double? {
        guard let first = waist.first, let last = waist.last, waist.count > 1 else { return nil }
        return last.value - first.value
    }

    var strengthExerciseNames: [String] {
        var seen = Set<String>()
        return strength.map(\.exerciseName).filter { seen.insert($0).inserted }
    }

    /// Change in top weight (first → latest) for each tracked lift.
    var strengthGains: [(name: String, gain: Double)] {
        strengthExerciseNames.compactMap { name in
            let points = strength.filter { $0.exerciseName == name }
            guard let first = points.first, let last = points.last, points.count > 1 else { return nil }
            return (name, last.kg - first.kg)
        }
    }

    func domain(for points: [AnalyticsPoint], including extra: Double? = nil, padding: Double = 1) -> ClosedRange<Double> {
        let values = points.map(\.value) + (extra.map { [$0] } ?? [])
        guard let low = values.min(), let high = values.max() else { return 0...1 }
        return (low - padding).rounded(.down)...(high + padding).rounded(.up)
    }

    static func average(_ values: [Double]) -> Double? {
        values.isEmpty ? nil : values.reduce(0, +) / Double(values.count)
    }

    static func signed(_ value: Double, decimals: Int = 1) -> String {
        if abs(value) < 0.05 { return "±0" }
        return (value > 0 ? "+" : "−") + abs(value).formatted(decimals: decimals)
    }
}
