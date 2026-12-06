//
//  HapticsService.swift
//  Fit30
//
//  Imperative haptics for places where `.sensoryFeedback` isn't convenient
//  (timers, async completions).
//

import Foundation
#if canImport(UIKit)
import UIKit
#endif

@MainActor
final class HapticsService {
    enum Style: Sendable {
        case light, medium, heavy, success, warning, error, selection
    }

    var isEnabled = true

    func play(_ style: Style) {
        guard isEnabled else { return }
        #if canImport(UIKit) && !os(watchOS)
        switch style {
        case .light: UIImpactFeedbackGenerator(style: .light).impactOccurred()
        case .medium: UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        case .heavy: UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
        case .success: UINotificationFeedbackGenerator().notificationOccurred(.success)
        case .warning: UINotificationFeedbackGenerator().notificationOccurred(.warning)
        case .error: UINotificationFeedbackGenerator().notificationOccurred(.error)
        case .selection: UISelectionFeedbackGenerator().selectionChanged()
        }
        #endif
    }
}
