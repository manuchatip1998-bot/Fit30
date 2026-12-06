//
//  WatchShims.swift — TYPECHECK ONLY (never part of the Xcode project)
//
//  macOS stand-ins for watchOS-only API used by Fit30Watch so the sources can
//  be type-checked with the Command Line Tools macOS SDK. Signatures mirror
//  the real watchOS SDK.
//

#if os(macOS)
import Foundation
import HealthKit

// MARK: WatchKit

enum WKHapticType: Int {
    case notification, directionUp, directionDown, success, failure, retry, start, stop, click
}

final class WKInterfaceDevice: NSObject {
    private static let shared = WKInterfaceDevice()
    class func current() -> WKInterfaceDevice { shared }
    func play(_ type: WKHapticType) {}
}

// MARK: WatchConnectivity

@objc enum WCSessionActivationState: Int {
    case notActivated, inactive, activated
}

final class WCSessionUserInfoTransfer: NSObject {
    var userInfo: [String: Any] { [:] }
    var isTransferring: Bool { false }
    func cancel() {}
}

@objc protocol WCSessionDelegate: NSObjectProtocol {
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?)
    @objc optional func sessionReachabilityDidChange(_ session: WCSession)
    @objc optional func session(_ session: WCSession, didReceiveMessage message: [String: Any])
    @objc optional func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any])
    @objc optional func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any])
    @objc optional func session(_ session: WCSession, didFinish userInfoTransfer: WCSessionUserInfoTransfer, error: Error?)
}

final class WCSession: NSObject {
    private static let shared = WCSession()
    class func isSupported() -> Bool { false }
    class var `default`: WCSession { shared }
    weak var delegate: WCSessionDelegate?
    var activationState: WCSessionActivationState { .notActivated }
    var isReachable: Bool { false }
    var isCompanionAppInstalled: Bool { false }
    var receivedApplicationContext: [String: Any] { [:] }
    func activate() {}
    func sendMessage(_ message: [String: Any], replyHandler: (([String: Any]) -> Void)?, errorHandler: ((Error) -> Void)? = nil) {}
    @discardableResult
    func transferUserInfo(_ userInfo: [String: Any] = [:]) -> WCSessionUserInfoTransfer { WCSessionUserInfoTransfer() }
}

// MARK: SwiftUI (watch-only container background placement)

import SwiftUI

extension ContainerBackgroundPlacement {
    static var tabView: ContainerBackgroundPlacement { fatalError("typecheck stub") }
}

// MARK: HealthKit (watch-only initializer)

extension HKWorkoutSession {
    convenience init(healthStore: HKHealthStore, configuration workoutConfiguration: HKWorkoutConfiguration) throws {
        fatalError("typecheck stub")
    }
}
#endif
