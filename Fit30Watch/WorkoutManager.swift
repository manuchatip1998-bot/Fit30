//
//  WorkoutManager.swift
//  Fit30Watch
//
//  Runs an HKWorkoutSession + HKLiveWorkoutBuilder on Apple Watch:
//  live heart rate, active energy, elapsed time, pause/resume/end, and a
//  summary that is saved to Health and sent to the iPhone.
//

import Foundation
import HealthKit
import Observation

@MainActor
@Observable
final class WorkoutManager: NSObject {
    enum SessionState: Equatable {
        case idle, starting, running, paused, ending, ended
    }

    private(set) var state: SessionState = .idle
    private(set) var startDate: Date?
    private(set) var heartRate: Double = 0
    private(set) var averageHeartRate: Double = 0
    private(set) var maxHeartRate: Double = 0
    private(set) var activeEnergy: Double = 0
    private(set) var lastSummary: WatchWorkoutSummary?
    private(set) var isAuthorized = false
    var errorMessage: String?

    /// Called with the summary when a workout finishes.
    @ObservationIgnored var onSummary: ((WatchWorkoutSummary) -> Void)?

    @ObservationIgnored private let store = HKHealthStore()
    @ObservationIgnored private var session: HKWorkoutSession?
    @ObservationIgnored private var builder: HKLiveWorkoutBuilder?
    @ObservationIgnored private var dayNumber: Int?

    var isActive: Bool { state == .running || state == .paused || state == .starting }

    // MARK: Authorization

    func requestAuthorization() async {
        guard HKHealthStore.isHealthDataAvailable() else {
            errorMessage = "Health data isn't available on this device."
            return
        }
        let share: Set<HKSampleType> = [
            HKObjectType.workoutType(),
            HKQuantityType(.activeEnergyBurned)
        ]
        let read: Set<HKObjectType> = [
            HKObjectType.workoutType(),
            HKQuantityType(.heartRate),
            HKQuantityType(.activeEnergyBurned)
        ]
        do {
            try await store.requestAuthorization(toShare: share, read: read)
            isAuthorized = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: Session control

    func start(focus: String, dayNumber: Int?) async {
        guard state == .idle || state == .ended else { return }
        if !isAuthorized { await requestAuthorization() }
        errorMessage = nil
        resetMetrics()
        state = .starting
        self.dayNumber = dayNumber

        let configuration = HKWorkoutConfiguration()
        configuration.activityType = Self.activityType(forFocus: focus)
        configuration.locationType = Self.activityType(forFocus: focus) == .mixedCardio ? .outdoor : .indoor

        do {
            let session = try HKWorkoutSession(healthStore: store, configuration: configuration)
            let builder = session.associatedWorkoutBuilder()
            builder.dataSource = HKLiveWorkoutDataSource(healthStore: store, workoutConfiguration: configuration)
            session.delegate = self
            builder.delegate = self
            self.session = session
            self.builder = builder

            let start = Date.now
            session.startActivity(with: start)
            try await builder.beginCollection(at: start)
            startDate = start
            state = .running
        } catch {
            errorMessage = error.localizedDescription
            session = nil
            builder = nil
            state = .idle
        }
    }

    func pause() {
        session?.pause()
    }

    func resume() {
        session?.resume()
    }

    func togglePause() {
        state == .paused ? resume() : pause()
    }

    func end() {
        guard isActive else { return }
        state = .ending
        session?.end()
    }

    /// Elapsed active time (pauses excluded).
    func elapsedTime(at date: Date) -> TimeInterval {
        builder?.elapsedTime(at: date) ?? 0
    }

    func dismissSummary() {
        lastSummary = nil
        state = .idle
    }

    // MARK: Internals

    private func resetMetrics() {
        heartRate = 0
        averageHeartRate = 0
        maxHeartRate = 0
        activeEnergy = 0
        lastSummary = nil
        startDate = nil
    }

    fileprivate func apply(heartRate: Double?, average: Double?, maximum: Double?, energy: Double?) {
        if let heartRate { self.heartRate = heartRate }
        if let average { averageHeartRate = average }
        if let maximum { maxHeartRate = maximum }
        if let energy { activeEnergy = energy }
    }

    fileprivate func sessionDidChange(to newState: HKWorkoutSessionState, date: Date) {
        switch newState {
        case .running:
            if state != .starting { state = .running }
        case .paused:
            state = .paused
        case .ended:
            Task { await finish(at: date) }
        default:
            break
        }
    }

    private func finish(at endDate: Date) async {
        guard let builder else {
            state = .ended
            return
        }
        do {
            try await builder.endCollection(at: endDate)
            _ = try await builder.finishWorkout()
        } catch {
            errorMessage = error.localizedDescription
        }
        let summary = WatchWorkoutSummary(
            dayNumber: dayNumber,
            startDate: startDate ?? endDate,
            endDate: endDate,
            activeCalories: activeEnergy,
            averageHeartRate: averageHeartRate > 0 ? averageHeartRate : nil,
            maxHeartRate: maxHeartRate > 0 ? maxHeartRate : nil
        )
        lastSummary = summary
        onSummary?(summary)
        session = nil
        self.builder = nil
        state = .ended
    }

    fileprivate func sessionDidFail(_ error: Error) {
        errorMessage = error.localizedDescription
        if state == .starting { state = .idle }
    }

    /// Maps the program focus (Fit30Snapshot.workoutFocus) to a HealthKit activity.
    static func activityType(forFocus focus: String) -> HKWorkoutActivityType {
        switch focus.lowercased() {
        case "push", "pull", "legs", "upper":
            .traditionalStrengthTraining
        case "full body":
            .functionalStrengthTraining
        case "cardio":
            .mixedCardio
        case "recovery":
            .flexibility
        default:
            .traditionalStrengthTraining
        }
    }
}

// MARK: - HKWorkoutSessionDelegate

extension WorkoutManager: HKWorkoutSessionDelegate {
    nonisolated func workoutSession(
        _ workoutSession: HKWorkoutSession,
        didChangeTo toState: HKWorkoutSessionState,
        from fromState: HKWorkoutSessionState,
        date: Date
    ) {
        Task { @MainActor in self.sessionDidChange(to: toState, date: date) }
    }

    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: Error) {
        Task { @MainActor in self.sessionDidFail(error) }
    }
}

// MARK: - HKLiveWorkoutBuilderDelegate

extension WorkoutManager: HKLiveWorkoutBuilderDelegate {
    nonisolated func workoutBuilderDidCollectEvent(_ workoutBuilder: HKLiveWorkoutBuilder) {}

    nonisolated func workoutBuilder(_ workoutBuilder: HKLiveWorkoutBuilder, didCollectDataOf collectedTypes: Set<HKSampleType>) {
        let bpm = HKUnit.count().unitDivided(by: .minute())
        var heartRate: Double?
        var average: Double?
        var maximum: Double?
        var energy: Double?

        for type in collectedTypes {
            guard let quantityType = type as? HKQuantityType,
                  let statistics = workoutBuilder.statistics(for: quantityType) else { continue }
            if quantityType == HKQuantityType(.heartRate) {
                heartRate = statistics.mostRecentQuantity()?.doubleValue(for: bpm)
                average = statistics.averageQuantity()?.doubleValue(for: bpm)
                maximum = statistics.maximumQuantity()?.doubleValue(for: bpm)
            } else if quantityType == HKQuantityType(.activeEnergyBurned) {
                energy = statistics.sumQuantity()?.doubleValue(for: .kilocalorie())
            }
        }

        Task { @MainActor in
            self.apply(heartRate: heartRate, average: average, maximum: maximum, energy: energy)
        }
    }
}
