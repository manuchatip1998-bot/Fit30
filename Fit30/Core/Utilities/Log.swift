//
//  Log.swift
//  Fit30
//

import Foundation
import os

/// Unified logging categories.
enum Log {
    private static let subsystem = Bundle.main.bundleIdentifier ?? "com.fit30.app"

    static let app = Logger(subsystem: subsystem, category: "app")
    static let persistence = Logger(subsystem: subsystem, category: "persistence")
    static let health = Logger(subsystem: subsystem, category: "healthkit")
    static let notifications = Logger(subsystem: subsystem, category: "notifications")
    static let sync = Logger(subsystem: subsystem, category: "sync")
}
