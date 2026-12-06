//
//  Fit30Palette.swift
//  Fit30 (Shared)
//
//  Brand colors used by the app, widgets and the watch app.
//

import SwiftUI

extension Color {
    /// Creates a color from a 24-bit RGB hex value, e.g. `Color(hex: 0xFF6B00)`.
    init(hex: UInt32, opacity: Double = 1) {
        let red = Double((hex >> 16) & 0xFF) / 255
        let green = Double((hex >> 8) & 0xFF) / 255
        let blue = Double(hex & 0xFF) / 255
        self.init(.sRGB, red: red, green: green, blue: blue, opacity: opacity)
    }
}

enum Fit30Palette {
    /// Brand accent — #FF6B00.
    static let orange = Color(hex: 0xFF6B00)
    static let orangeLight = Color(hex: 0xFFA24C)
    static let orangeDeep = Color(hex: 0xE04E00)

    static let workout = Color(hex: 0xFF6B00)
    static let calories = Color(hex: 0xB4F000)
    static let water = Color(hex: 0x1EC8FF)
    static let sleep = Color(hex: 0x8E7CFF)
    static let protein = Color(hex: 0xFF375F)
    static let carbs = Color(hex: 0xFFD60A)
    static let fat = Color(hex: 0xBF5AF2)
    static let steps = Color(hex: 0x30D158)
    static let heart = Color(hex: 0xFF453A)

    static let success = Color(hex: 0x30D158)
    static let warning = Color(hex: 0xFFB020)
    static let danger = Color(hex: 0xFF453A)

    static let background = Color(hex: 0x050506)
    static let surface = Color(hex: 0x141417)
    static let surfaceElevated = Color(hex: 0x1D1D22)
    static let stroke = Color.white.opacity(0.08)

    static let workoutGradient = LinearGradient(
        colors: [orangeDeep, orange, orangeLight],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let waterGradient = LinearGradient(
        colors: [Color(hex: 0x0A84FF), water],
        startPoint: .bottom,
        endPoint: .top
    )
}
