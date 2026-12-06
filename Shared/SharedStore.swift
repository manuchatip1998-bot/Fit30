//
//  SharedStore.swift
//  Fit30 (Shared)
//
//  Reads/writes the widget snapshot and a queue of water entries created
//  outside the app (interactive widgets). The iOS app drains the queue into
//  SwiftData whenever it becomes active.
//

import Foundation

struct PendingWaterEntry: Codable, Equatable, Identifiable, Sendable {
    var id: UUID
    var amountMl: Int
    var date: Date
    var source: String

    init(id: UUID = UUID(), amountMl: Int, date: Date = .now, source: String) {
        self.id = id
        self.amountMl = amountMl
        self.date = date
        self.source = source
    }
}

enum SharedStore {
    private static let snapshotKey = "fit30.snapshot.v1"
    private static let pendingWaterKey = "fit30.pendingWater.v1"

    private static let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .secondsSince1970
        return encoder
    }()

    private static let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .secondsSince1970
        return decoder
    }()

    // MARK: Snapshot

    static func saveSnapshot(_ snapshot: Fit30Snapshot, defaults: UserDefaults = AppGroup.defaults) {
        guard let data = try? encoder.encode(snapshot) else { return }
        defaults.set(data, forKey: snapshotKey)
    }

    static func loadSnapshot(defaults: UserDefaults = AppGroup.defaults) -> Fit30Snapshot? {
        guard let data = defaults.data(forKey: snapshotKey) else { return nil }
        return try? decoder.decode(Fit30Snapshot.self, from: data)
    }

    /// The snapshot to display right now: today's snapshot, a rolled-over copy of
    /// yesterday's, or the placeholder when nothing has been published yet.
    static func currentSnapshot(now: Date = .now, defaults: UserDefaults = AppGroup.defaults) -> Fit30Snapshot {
        guard let snapshot = loadSnapshot(defaults: defaults) else { return .placeholder }
        return snapshot.isCurrent(on: now) ? snapshot : snapshot.rolledOver(to: now)
    }

    static func encode(_ snapshot: Fit30Snapshot) -> Data? { try? encoder.encode(snapshot) }
    static func decodeSnapshot(from data: Data) -> Fit30Snapshot? { try? decoder.decode(Fit30Snapshot.self, from: data) }
    static func encode(_ summary: WatchWorkoutSummary) -> Data? { try? encoder.encode(summary) }
    static func decodeSummary(from data: Data) -> WatchWorkoutSummary? { try? decoder.decode(WatchWorkoutSummary.self, from: data) }

    // MARK: Pending water (written by widgets)

    /// Adds water from outside the app and optimistically updates the snapshot so
    /// widgets reflect the change immediately.
    static func enqueueWater(_ amountMl: Int, source: String, now: Date = .now, defaults: UserDefaults = AppGroup.defaults) {
        var queue = pendingWater(defaults: defaults)
        queue.append(PendingWaterEntry(amountMl: amountMl, date: now, source: source))
        if let data = try? encoder.encode(queue) {
            defaults.set(data, forKey: pendingWaterKey)
        }

        var snapshot = currentSnapshot(now: now, defaults: defaults)
        snapshot.waterMl += amountMl
        snapshot.generatedAt = now
        saveSnapshot(snapshot, defaults: defaults)
    }

    static func pendingWater(defaults: UserDefaults = AppGroup.defaults) -> [PendingWaterEntry] {
        guard let data = defaults.data(forKey: pendingWaterKey),
              let queue = try? decoder.decode([PendingWaterEntry].self, from: data) else { return [] }
        return queue
    }

    /// Returns and clears every pending entry.
    static func drainPendingWater(defaults: UserDefaults = AppGroup.defaults) -> [PendingWaterEntry] {
        let queue = pendingWater(defaults: defaults)
        defaults.removeObject(forKey: pendingWaterKey)
        return queue
    }
}
