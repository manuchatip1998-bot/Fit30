//
//  ProgressViewModel.swift
//  Fit30
//
//  Body measurements, weight trend, weekly photos, monthly comparison and
//  smart recommendations for the Progress tab.
//

import Foundation
import Observation
import PhotosUI
import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

enum ProgressChartRange: String, CaseIterable, Identifiable, Sendable {
    case twoWeeks = "2W"
    case month = "1M"
    case all = "All"

    var id: String { rawValue }

    var days: Int? {
        switch self {
        case .twoWeeks: 14
        case .month: 30
        case .all: nil
        }
    }

    var accessibilityName: String {
        switch self {
        case .twoWeeks: "Two weeks"
        case .month: "One month"
        case .all: "All time"
        }
    }
}

/// Latest value of a body metric and its change since the first record.
struct ProgressMetricSummary: Identifiable, Hashable {
    let metric: BodyMetric
    let latest: Double?
    let first: Double?

    var id: String { metric.id }

    var change: Double? {
        guard let latest, let first else { return nil }
        return latest - first
    }

    /// `true` = moving in the desired direction, `false` = the wrong way, `nil` = no meaningful change.
    var isImprovement: Bool? {
        guard let change, abs(change) >= 0.05 else { return nil }
        return metric.lowerIsBetter ? change < 0 : change > 0
    }
}

/// One row of the "this month vs last month" table.
struct ProgressMonthlyRow: Identifiable, Hashable {
    let title: String
    let symbol: String
    let unit: String
    let decimals: Int
    let lastMonth: Double?
    let thisMonth: Double?
    let lowerIsBetter: Bool

    var id: String { title }

    var delta: Double? {
        guard let thisMonth, let lastMonth else { return nil }
        return thisMonth - lastMonth
    }

    var isImprovement: Bool? {
        guard let delta, abs(delta) > 0.0001 else { return nil }
        return lowerIsBetter ? delta < 0 : delta > 0
    }

    func text(_ value: Double?) -> String {
        guard let value else { return "—" }
        return value.formatted(decimals: decimals)
    }

    var deltaText: String {
        guard let delta else { return "—" }
        if abs(delta) < 0.0001 { return "0" }
        let sign = delta > 0 ? "+" : "−"
        return sign + abs(delta).formatted(decimals: decimals)
    }
}

struct ProgressPhotoWeek: Identifiable {
    let week: Int
    let photos: [ProgressPhoto]

    var id: Int { week }
}

enum ProgressPhotoProcessing {
    /// Downscales to at most `maxDimension` px on the long edge and re-encodes as JPEG.
    static func downscaledJPEG(from data: Data, maxDimension: CGFloat = 1600, quality: CGFloat = 0.8) -> Data? {
        guard let image = UIImage(data: data) else { return nil }
        let size = image.size
        guard size.width > 0, size.height > 0 else { return nil }
        let scale = min(1, maxDimension / max(size.width, size.height))
        let target = CGSize(width: (size.width * scale).rounded(), height: (size.height * scale).rounded())
        let resized = scale < 1 ? (image.preparingThumbnail(of: target) ?? image) : image
        return resized.jpegData(compressionQuality: quality)
    }
}

@MainActor
@Observable
final class ProgressViewModel {
    @ObservationIgnored let container: AppContainer

    private(set) var measurements: [BodyMeasurement] = []
    private(set) var photos: [ProgressPhoto] = []
    private(set) var recommendations: [Recommendation] = []
    private(set) var monthlyRows: [ProgressMonthlyRow] = []
    private(set) var appliedRecommendationIDs: Set<String> = []

    private(set) var startWeight: Double = 0
    private(set) var currentWeight: Double = 0
    private(set) var goalWeight: Double = 0
    private(set) var heightCm: Double = 0
    private(set) var startWaist: Double = 0
    private(set) var goalWaist: Double = 0
    private(set) var calorieTarget: Int = 0
    private(set) var calorieAdjustment: Int = 0
    private(set) var currentWeek: Int = 1

    var chartRange: ProgressChartRange = .month
    var showGoalOnChart = false
    var comparisonPose: PhotoPose = .front
    var newPhotoPose: PhotoPose = .front
    private(set) var isImportingPhoto = false
    var errorMessage: String?

    init(container: AppContainer) {
        self.container = container
    }

    func load() {
        let profile = container.profile
        startWeight = profile.startWeightKg
        currentWeight = profile.currentWeightKg
        goalWeight = profile.goalWeightKg
        heightCm = profile.heightCm
        startWaist = profile.startWaistCm
        goalWaist = profile.goalWaistCm
        calorieTarget = profile.effectiveCalorieTarget
        calorieAdjustment = profile.calorieAdjustment
        currentWeek = container.programService.weekNumber(forDay: container.todayDayNumber)
        measurements = container.measurementRepository.all()
        photos = container.measurementRepository.photos()
        recommendations = container.recommendations()
        monthlyRows = makeMonthlyRows()
    }

    // MARK: Weight

    var kgLost: Double { max(startWeight - currentWeight, 0) }
    var kgToGo: Double { max(currentWeight - goalWeight, 0) }

    var weightProgress: Double {
        let total = startWeight - goalWeight
        guard total > 0 else { return 0 }
        return min(max((startWeight - currentWeight) / total, 0), 1)
    }

    var allWeightPoints: [WeightPoint] {
        measurements.compactMap { measurement in
            measurement.weightKg.map { WeightPoint(date: measurement.date, kg: $0) }
        }
    }

    var weightPoints: [WeightPoint] {
        guard let days = chartRange.days else { return allWeightPoints }
        let cutoff = Date.now.startOfDay.adding(days: -days)
        return allWeightPoints.filter { $0.date >= cutoff }
    }

    var weightDomain: ClosedRange<Double> {
        let values = weightPoints.map(\.kg) + (showGoalOnChart ? [goalWeight] : [])
        guard let low = values.min(), let high = values.max() else {
            return (goalWeight - 1)...(max(startWeight, goalWeight) + 1)
        }
        return (low - 1).rounded(.down)...(high + 1).rounded(.up)
    }

    var weightTrendSummary: String {
        let points = weightPoints
        guard let first = points.first, let last = points.last, points.count > 1 else {
            return "Not enough weigh-ins yet"
        }
        let days = max(first.date.days(until: last.date), 1)
        let change = last.kg - first.kg
        let direction = change < 0 ? "down" : (change > 0 ? "up" : "unchanged")
        return "\(first.kg.formatted(decimals: 1)) to \(last.kg.formatted(decimals: 1)) kg over \(days) days, \(direction) \(abs(change).formatted(decimals: 1)) kg"
    }

    // MARK: Body composition

    var bmi: Double { BodyMath.bmi(weightKg: currentWeight, heightCm: heightCm) }
    var bmiCategory: String { BodyMath.bmiCategory(bmi) }

    func latest(_ metric: BodyMetric) -> Double? {
        measurements.reversed().lazy.compactMap { $0.value(for: metric) }.first
    }

    func first(_ metric: BodyMetric) -> Double? {
        measurements.lazy.compactMap { $0.value(for: metric) }.first
    }

    var currentWaist: Double { latest(.waist) ?? startWaist }
    var bodyFat: Double? { latest(.bodyFat) }

    var waistProgress: Double {
        let reference = first(.waist) ?? startWaist
        let total = reference - goalWaist
        guard total > 0 else { return currentWaist <= goalWaist ? 1 : 0 }
        return min(max((reference - currentWaist) / total, 0), 1)
    }

    var waistToGo: Double { max(currentWaist - goalWaist, 0) }

    var metricSummaries: [ProgressMetricSummary] {
        BodyMetric.allCases.map { metric in
            switch metric {
            case .weight:
                ProgressMetricSummary(metric: metric, latest: latest(.weight) ?? currentWeight, first: startWeight)
            case .waist:
                ProgressMetricSummary(metric: metric, latest: latest(.waist), first: first(.waist) ?? startWaist)
            default:
                ProgressMetricSummary(metric: metric, latest: latest(metric), first: first(metric))
            }
        }
    }

    // MARK: Photos

    var photoWeeks: [ProgressPhotoWeek] {
        Dictionary(grouping: photos, by: \.weekNumber)
            .map { ProgressPhotoWeek(week: $0.key, photos: $0.value.sorted { $0.date < $1.date }) }
            .sorted { $0.week > $1.week }
    }

    /// First and latest photo of the selected pose (needs at least two).
    var comparisonPair: (first: ProgressPhoto, latest: ProgressPhoto)? {
        let matching = photos.filter { $0.pose == comparisonPose }.sorted { $0.date < $1.date }
        guard matching.count >= 2, let first = matching.first, let last = matching.last else { return nil }
        return (first, last)
    }

    func importPhoto(from item: PhotosPickerItem) async {
        isImportingPhoto = true
        defer { isImportingPhoto = false }
        do {
            guard let data = try await item.loadTransferable(type: Data.self) else {
                errorMessage = "That photo couldn't be loaded."
                return
            }
            let jpeg = await Task.detached(priority: .userInitiated) {
                ProgressPhotoProcessing.downscaledJPEG(from: data)
            }.value
            guard let jpeg else {
                errorMessage = "That image format isn't supported."
                return
            }
            let photo = ProgressPhoto(date: .now, pose: newPhotoPose, weekNumber: currentWeek, imageData: jpeg)
            container.measurementRepository.addPhoto(photo)
            container.haptics.play(.success)
            container.notifyDataChanged()
            container.evaluateProgress()
            load()
        } catch {
            errorMessage = "Import failed: \(error.localizedDescription)"
        }
    }

    func deletePhoto(_ photo: ProgressPhoto) {
        container.measurementRepository.deletePhoto(photo)
        container.haptics.play(.warning)
        container.notifyDataChanged()
        load()
    }

    // MARK: Recommendations

    func isApplied(_ recommendation: Recommendation) -> Bool {
        appliedRecommendationIDs.contains(recommendation.id)
    }

    func apply(_ recommendation: Recommendation) {
        guard let adjustment = recommendation.calorieAdjustment, !isApplied(recommendation) else { return }
        container.applyCalorieAdjustment(adjustment)
        appliedRecommendationIDs.insert(recommendation.id)
        container.haptics.play(.success)
        load()
    }

    // MARK: Monthly comparison

    var thisMonthName: String { Date.now.formatted(.dateTime.month(.abbreviated)) }

    var lastMonthName: String {
        let last = Calendar.current.date(byAdding: .month, value: -1, to: Date.now.startOfMonth) ?? .now
        return last.formatted(.dateTime.month(.abbreviated))
    }

    private func makeMonthlyRows() -> [ProgressMonthlyRow] {
        let calendar = Calendar.current
        let thisStart = Date.now.startOfMonth
        let lastStart = calendar.date(byAdding: .month, value: -1, to: thisStart) ?? thisStart
        let thisMonth = monthStats(DateInterval(start: thisStart, end: Date.now.endOfDay))
        let lastMonth = monthStats(DateInterval(start: lastStart, end: thisStart))

        return [
            ProgressMonthlyRow(title: "Avg Weight", symbol: "scalemass.fill", unit: "kg", decimals: 1,
                               lastMonth: lastMonth.weight, thisMonth: thisMonth.weight, lowerIsBetter: true),
            ProgressMonthlyRow(title: "Avg Waist", symbol: "ruler.fill", unit: "cm", decimals: 1,
                               lastMonth: lastMonth.waist, thisMonth: thisMonth.waist, lowerIsBetter: true),
            ProgressMonthlyRow(title: "Workouts", symbol: "dumbbell.fill", unit: "", decimals: 0,
                               lastMonth: lastMonth.workouts, thisMonth: thisMonth.workouts, lowerIsBetter: false),
            ProgressMonthlyRow(title: "Avg Water", symbol: "drop.fill", unit: "L", decimals: 1,
                               lastMonth: lastMonth.water, thisMonth: thisMonth.water, lowerIsBetter: false),
            ProgressMonthlyRow(title: "Avg Sleep", symbol: "moon.zzz.fill", unit: "h", decimals: 1,
                               lastMonth: lastMonth.sleep, thisMonth: thisMonth.sleep, lowerIsBetter: false),
            ProgressMonthlyRow(title: "Meals Eaten", symbol: "fork.knife", unit: "", decimals: 0,
                               lastMonth: lastMonth.meals, thisMonth: thisMonth.meals, lowerIsBetter: false)
        ]
    }

    private func monthStats(_ interval: DateInterval) -> (weight: Double?, waist: Double?, workouts: Double, water: Double?, sleep: Double?, meals: Double) {
        func average(_ values: [Double]) -> Double? {
            values.isEmpty ? nil : values.reduce(0, +) / Double(values.count)
        }
        let measurements = container.measurementRepository.measurements(in: interval)
        let water = container.waterRepository.dailyTotals(in: interval).values.map { Double($0) / 1000 }
        let sleep = container.sleepRepository.entries(in: interval).map(\.hours)
        let workouts = container.workoutRepository.logs(in: interval).filter(\.isCompleted).count
        let meals = container.mealRepository.logs(in: interval).filter(\.isEaten).count
        return (
            average(measurements.compactMap(\.weightKg)),
            average(measurements.compactMap(\.waistCm)),
            Double(workouts),
            average(water),
            average(sleep),
            Double(meals)
        )
    }
}
