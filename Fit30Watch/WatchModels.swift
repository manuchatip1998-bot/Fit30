//
//  WatchModels.swift
//  Fit30Watch
//
//  Rest timer, offline water tally and resting heart-rate lookup.
//

import Foundation
import HealthKit
import Observation
#if canImport(WatchKit)
import WatchKit
#endif

// MARK: - Rest timer

@MainActor
@Observable
final class RestTimer {
    static let presets = [60, 90, 120]

    private(set) var endDate: Date?
    private(set) var duration: TimeInterval = 0

    @ObservationIgnored private var completionTask: Task<Void, Never>?

    var isRunning: Bool { endDate.map { $0 > .now } ?? false }

    func remaining(at date: Date) -> TimeInterval {
        guard let endDate else { return 0 }
        return max(endDate.timeIntervalSince(date), 0)
    }

    func progress(at date: Date) -> Double {
        guard duration > 0 else { return 0 }
        return 1 - remaining(at: date) / duration
    }

    func start(seconds: Int) {
        let end = Date.now.addingTimeInterval(TimeInterval(seconds))
        duration = TimeInterval(seconds)
        endDate = end
        WKInterfaceDevice.current().play(.start)

        completionTask?.cancel()
        completionTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(seconds))
            guard !Task.isCancelled, let self, self.endDate == end else { return }
            WKInterfaceDevice.current().play(.notification)
            self.endDate = nil
        }
    }

    func addTime(_ seconds: Int) {
        guard let endDate else { return }
        start(seconds: Int(endDate.timeIntervalSinceNow.rounded()) + seconds)
    }

    func cancel() {
        completionTask?.cancel()
        completionTask = nil
        endDate = nil
        WKInterfaceDevice.current().play(.stop)
    }
}

// MARK: - Water (offline tally)

/// Water logged on the watch today. Entries are kept locally (so the total is
/// right while offline) and also queued to the iPhone, which owns the real log.
@MainActor
@Observable
final class WatchWaterStore {
    static let quickAmounts = [250, 500, 750]

    private(set) var entries: [PendingWaterEntry] = []

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let key = "fit30.watch.water.v1"
    @ObservationIgnored private let calendar: Calendar

    init(defaults: UserDefaults = .standard, calendar: Calendar = .current) {
        self.defaults = defaults
        self.calendar = calendar
        load()
    }

    /// Water logged on the watch today.
    var localTodayMl: Int {
        entries.filter { calendar.isDateInToday($0.date) }.reduce(0) { $0 + $1.amountMl }
    }

    /// Best estimate of today's total: the phone's snapshot plus anything logged
    /// on the watch after that snapshot was generated.
    func todayTotal(snapshot: Fit30Snapshot?) -> Int {
        guard let snapshot, snapshot.isCurrent(calendar: calendar) else { return localTodayMl }
        let unsynced = entries
            .filter { calendar.isDateInToday($0.date) && $0.date > snapshot.generatedAt }
            .reduce(0) { $0 + $1.amountMl }
        return snapshot.waterMl + unsynced
    }

    func add(_ amountMl: Int, date: Date = .now) {
        entries.append(PendingWaterEntry(amountMl: amountMl, date: date, source: "watch"))
        persist()
    }

    private func load() {
        guard let data = defaults.data(forKey: key),
              let decoded = try? JSONDecoder().decode([PendingWaterEntry].self, from: data) else { return }
        // Reset daily: keep only today's entries.
        entries = decoded.filter { calendar.isDateInToday($0.date) }
    }

    private func persist() {
        entries = entries.filter { calendar.isDateInToday($0.date) }
        if let data = try? JSONEncoder().encode(entries) {
            defaults.set(data, forKey: key)
        }
    }
}

// MARK: - Heart rate (outside workouts)

@MainActor
@Observable
final class HeartRateMonitor {
    private(set) var latestBPM: Double?
    private(set) var sampleDate: Date?

    @ObservationIgnored private let store = HKHealthStore()

    func requestAuthorization() async {
        guard HKHealthStore.isHealthDataAvailable() else { return }
        try? await store.requestAuthorization(toShare: [], read: [HKQuantityType(.heartRate)])
    }

    /// Fetches the most recent heart-rate sample from Health.
    func refresh() async {
        guard HKHealthStore.isHealthDataAvailable() else { return }
        let descriptor = HKSampleQueryDescriptor(
            predicates: [.quantitySample(type: HKQuantityType(.heartRate))],
            sortDescriptors: [SortDescriptor(\.endDate, order: .reverse)],
            limit: 1
        )
        guard let sample = try? await descriptor.result(for: store).first else { return }
        latestBPM = sample.quantity.doubleValue(for: HKUnit.count().unitDivided(by: .minute()))
        sampleDate = sample.endDate
    }
}
