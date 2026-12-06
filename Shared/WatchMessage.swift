//
//  WatchMessage.swift
//  Fit30 (Shared)
//
//  Keys for the WatchConnectivity payloads exchanged between iPhone and Watch.
//

import Foundation

enum WatchMessage {
    static let kindKey = "kind"
    static let amountKey = "amountMl"
    static let dateKey = "date"
    static let snapshotKey = "snapshot"
    static let summaryKey = "summary"

    enum Kind: String, Sendable {
        /// Watch → iPhone: `amountMl` (Int) and `date` (TimeInterval since 1970).
        case addWater
        /// Watch → iPhone: `summary` (JSON encoded `WatchWorkoutSummary`).
        case workoutSummary
        /// iPhone → Watch: `snapshot` (JSON encoded `Fit30Snapshot`).
        case snapshot
        /// Watch → iPhone: ask for a fresh snapshot.
        case requestSnapshot
    }

    static func addWater(_ amountMl: Int, date: Date = .now) -> [String: Any] {
        [kindKey: Kind.addWater.rawValue, amountKey: amountMl, dateKey: date.timeIntervalSince1970]
    }

    static func workoutSummary(_ summary: WatchWorkoutSummary) -> [String: Any]? {
        guard let data = SharedStore.encode(summary) else { return nil }
        return [kindKey: Kind.workoutSummary.rawValue, summaryKey: data]
    }

    static func snapshot(_ snapshot: Fit30Snapshot) -> [String: Any]? {
        guard let data = SharedStore.encode(snapshot) else { return nil }
        return [kindKey: Kind.snapshot.rawValue, snapshotKey: data]
    }

    static var requestSnapshot: [String: Any] {
        [kindKey: Kind.requestSnapshot.rawValue]
    }

    static func kind(of payload: [String: Any]) -> Kind? {
        (payload[kindKey] as? String).flatMap(Kind.init(rawValue:))
    }
}
