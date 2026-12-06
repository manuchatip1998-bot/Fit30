//
//  AppGroup.swift
//  Fit30 (Shared: iOS app · Widgets · watchOS)
//

import Foundation

/// Identifiers shared by every Fit30 target.
/// Change `identifier` (and the matching entitlements) if you use a different bundle prefix.
enum AppGroup {
    static let identifier = "group.com.fit30.app"

    /// Shared defaults for the app group. Falls back to `.standard` when the group
    /// entitlement is missing (e.g. unit tests or a misconfigured signing setup).
    static var defaults: UserDefaults {
        UserDefaults(suiteName: identifier) ?? .standard
    }
}

/// `fit30://<route>` deep links used by widgets, notifications and the watch app.
enum DeepLink: String, CaseIterable, Sendable {
    case dashboard
    case workout
    case nutrition
    case water
    case sleep
    case progress
    case profile

    static let scheme = "fit30"

    var url: URL {
        URL(string: "\(Self.scheme)://\(rawValue)") ?? URL(fileURLWithPath: "/")
    }

    init?(url: URL) {
        guard url.scheme == Self.scheme,
              let host = url.host(),
              let link = DeepLink(rawValue: host.lowercased()) else { return nil }
        self = link
    }
}
