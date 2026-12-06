//
//  WatchConnectivityManager.swift
//  Fit30Watch
//
//  Watch side of WatchConnectivity:
//  • receives today's snapshot from the iPhone (application context),
//  • persists it so the watch app works offline,
//  • sends water logs and workout summaries with `transferUserInfo`
//    (queued by the system while the phone is unreachable).
//

import Foundation
import Observation
#if canImport(WatchConnectivity)
import WatchConnectivity
#endif

@MainActor
@Observable
final class WatchConnectivityManager: NSObject {
    private(set) var snapshot: Fit30Snapshot?
    private(set) var isReachable = false
    private(set) var lastSyncDate: Date?

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let snapshotKey = "fit30.watch.snapshot.v1"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        super.init()
        if let data = defaults.data(forKey: snapshotKey) {
            snapshot = SharedStore.decodeSnapshot(from: data)
            lastSyncDate = snapshot?.generatedAt
        }
    }

    /// Today's view of the snapshot — rolled over to an empty day if it is stale.
    var todaySnapshot: Fit30Snapshot? {
        guard let snapshot else { return nil }
        return snapshot.isCurrent() ? snapshot : snapshot.rolledOver()
    }

    func activate() {
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        session.delegate = self
        session.activate()
    }

    // MARK: Outgoing

    /// Queued delivery: the system retries until the iPhone receives it.
    func sendWater(_ amountMl: Int, date: Date = .now) {
        guard WCSession.isSupported(), WCSession.default.activationState == .activated else { return }
        WCSession.default.transferUserInfo(WatchMessage.addWater(amountMl, date: date))
    }

    func sendWorkoutSummary(_ summary: WatchWorkoutSummary) {
        guard WCSession.isSupported(),
              WCSession.default.activationState == .activated,
              let payload = WatchMessage.workoutSummary(summary) else { return }
        WCSession.default.transferUserInfo(payload)
    }

    func requestSnapshot() {
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        guard session.activationState == .activated, session.isReachable else { return }
        // If the phone becomes unreachable mid-send, the cached snapshot stays on screen.
        session.sendMessage(WatchMessage.requestSnapshot, replyHandler: nil, errorHandler: nil)
    }

    // MARK: Incoming

    fileprivate func handle(_ payload: [String: Any]) {
        guard WatchMessage.kind(of: payload) == .snapshot,
              let data = payload[WatchMessage.snapshotKey] as? Data,
              let incoming = SharedStore.decodeSnapshot(from: data) else { return }
        if let snapshot, snapshot.generatedAt > incoming.generatedAt { return }
        snapshot = incoming
        lastSyncDate = .now
        defaults.set(data, forKey: snapshotKey)
    }

    fileprivate func updateReachability(_ reachable: Bool) {
        let becameReachable = reachable && !isReachable
        isReachable = reachable
        if becameReachable { requestSnapshot() }
    }
}

extension WatchConnectivityManager: WCSessionDelegate {
    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        let context = SendablePayloadBox(session.receivedApplicationContext)
        let reachable = session.isReachable
        Task { @MainActor in
            if !context.value.isEmpty { self.handle(context.value) }
            self.updateReachability(reachable)
            self.requestSnapshot()
        }
    }

    nonisolated func sessionReachabilityDidChange(_ session: WCSession) {
        let reachable = session.isReachable
        Task { @MainActor in self.updateReachability(reachable) }
    }

    nonisolated func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        let payload = SendablePayloadBox(applicationContext)
        Task { @MainActor in self.handle(payload.value) }
    }

    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        let payload = SendablePayloadBox(message)
        Task { @MainActor in self.handle(payload.value) }
    }

    nonisolated func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any]) {
        let payload = SendablePayloadBox(userInfo)
        Task { @MainActor in self.handle(payload.value) }
    }
}

/// Wraps a property-list dictionary so it can hop onto the main actor.
struct SendablePayloadBox: @unchecked Sendable {
    let value: [String: Any]
    init(_ value: [String: Any]) { self.value = value }
}
