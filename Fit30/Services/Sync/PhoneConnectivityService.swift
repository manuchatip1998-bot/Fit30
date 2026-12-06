//
//  PhoneConnectivityService.swift
//  Fit30
//
//  iPhone side of WatchConnectivity. Sends today's snapshot to the watch and
//  receives water logs and workout summaries (queued by the system when the
//  phone is unreachable, so nothing is lost offline).
//

import Foundation
#if canImport(WatchConnectivity)
import WatchConnectivity
#endif

@MainActor
final class PhoneConnectivityService: NSObject {
    var onWaterReceived: ((Int, Date) -> Void)?
    var onWorkoutSummary: ((WatchWorkoutSummary) -> Void)?
    var onSnapshotRequested: (() -> Void)?

    private var lastSnapshot: Fit30Snapshot?

    func activate() {
        #if canImport(WatchConnectivity)
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
        #endif
    }

    func send(_ snapshot: Fit30Snapshot) {
        lastSnapshot = snapshot
        #if canImport(WatchConnectivity)
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        guard session.activationState == .activated, session.isPaired, session.isWatchAppInstalled,
              let payload = WatchMessage.snapshot(snapshot) else { return }
        do {
            try session.updateApplicationContext(payload)
        } catch {
            Log.sync.error("updateApplicationContext failed: \(error.localizedDescription, privacy: .public)")
        }
        #endif
    }

    fileprivate func handle(_ payload: [String: Any]) {
        switch WatchMessage.kind(of: payload) {
        case .addWater:
            guard let amount = payload[WatchMessage.amountKey] as? Int else { return }
            let time = (payload[WatchMessage.dateKey] as? TimeInterval).map(Date.init(timeIntervalSince1970:)) ?? .now
            onWaterReceived?(amount, time)
        case .workoutSummary:
            guard let data = payload[WatchMessage.summaryKey] as? Data,
                  let summary = SharedStore.decodeSummary(from: data) else { return }
            onWorkoutSummary?(summary)
        case .requestSnapshot:
            onSnapshotRequested?()
            if let lastSnapshot { send(lastSnapshot) }
        case .snapshot, .none:
            break
        }
    }
}

#if canImport(WatchConnectivity)
extension PhoneConnectivityService: WCSessionDelegate {
    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        if let error {
            Log.sync.error("WCSession activation failed: \(error.localizedDescription, privacy: .public)")
        }
    }

    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}

    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }

    nonisolated func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
        let payload = SendablePayload(userInfo)
        Task { @MainActor in self.handle(payload.value) }
    }

    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        let payload = SendablePayload(message)
        Task { @MainActor in self.handle(payload.value) }
    }
}
#endif

/// Wraps a property-list dictionary so it can cross into the main actor.
struct SendablePayload: @unchecked Sendable {
    let value: [String: Any]
    init(_ value: [String: Any]) { self.value = value }
}
