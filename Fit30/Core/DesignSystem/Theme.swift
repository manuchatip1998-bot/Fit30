//
//  Theme.swift
//  Fit30
//
//  Design tokens: dark mode, orange accent (#FF6B00), rounded glass cards.
//

import SwiftUI

enum Theme {
    static let accent = Fit30Palette.orange
    static let background = Fit30Palette.background
    static let surface = Fit30Palette.surface
    static let surfaceElevated = Fit30Palette.surfaceElevated

    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let s: CGFloat = 12
        static let m: CGFloat = 16
        static let l: CGFloat = 20
        static let xl: CGFloat = 24
        static let xxl: CGFloat = 32
    }

    enum Radius {
        static let small: CGFloat = 12
        static let medium: CGFloat = 18
        static let card: CGFloat = 24
        static let pill: CGFloat = 100
    }

    enum Motion {
        static let spring = Animation.spring(response: 0.45, dampingFraction: 0.82)
        static let bouncy = Animation.spring(response: 0.5, dampingFraction: 0.65)
        static let ring = Animation.spring(response: 1.0, dampingFraction: 0.85)
        static let quick = Animation.easeOut(duration: 0.2)
    }

    /// Background used behind every screen: near-black with a subtle orange glow.
    static var screenBackground: some View {
        ZStack {
            background
            RadialGradient(
                colors: [accent.opacity(0.18), .clear],
                center: .topLeading,
                startRadius: 10,
                endRadius: 420
            )
            RadialGradient(
                colors: [Fit30Palette.sleep.opacity(0.10), .clear],
                center: .bottomTrailing,
                startRadius: 10,
                endRadius: 380
            )
        }
        .ignoresSafeArea()
    }

    static func color(for focus: WorkoutFocus) -> Color {
        switch focus {
        case .push: Fit30Palette.orange
        case .pull: Color(hex: 0x0A84FF)
        case .legs: Fit30Palette.steps
        case .cardio: Fit30Palette.protein
        case .upper: Fit30Palette.fat
        case .fullBody: Fit30Palette.carbs
        case .recovery: Fit30Palette.water
        }
    }

    static func color(for difficulty: Difficulty) -> Color {
        switch difficulty {
        case .beginner: Fit30Palette.success
        case .intermediate: Fit30Palette.warning
        case .advanced: Fit30Palette.danger
        }
    }

    static func color(for risk: G6PDRisk) -> Color {
        switch risk {
        case .safe: Fit30Palette.success
        case .caution: Fit30Palette.warning
        case .avoid: Fit30Palette.danger
        }
    }

    static func color(for mealType: MealType) -> Color {
        switch mealType {
        case .breakfast: Fit30Palette.carbs
        case .lunch: Fit30Palette.orange
        case .snack: Fit30Palette.steps
        case .dinner: Fit30Palette.sleep
        }
    }
}

// MARK: - View modifiers

struct GlassCardModifier: ViewModifier {
    var padding: CGFloat = Theme.Spacing.m
    var cornerRadius: CGFloat = Theme.Radius.card
    var tint: Color?

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [(tint ?? .white).opacity(tint == nil ? 0.04 : 0.14), .clear],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    }
            }
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [.white.opacity(0.16), .white.opacity(0.03)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            }
    }
}

extension View {
    /// Rounded glassmorphism card.
    func glassCard(padding: CGFloat = Theme.Spacing.m, cornerRadius: CGFloat = Theme.Radius.card, tint: Color? = nil) -> some View {
        modifier(GlassCardModifier(padding: padding, cornerRadius: cornerRadius, tint: tint))
    }

    /// Standard screen background + hidden default list/scroll background.
    func fit30ScreenBackground() -> some View {
        background(Theme.screenBackground)
            .scrollContentBackground(.hidden)
    }

    /// Applies `transform` only when `condition` is true.
    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition { transform(self) } else { self }
    }
}

// MARK: - Button styles

struct PrimaryButtonStyle: ButtonStyle {
    var tint: Color = Theme.accent

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 52)
            .padding(.horizontal, Theme.Spacing.m)
            .background(
                RoundedRectangle(cornerRadius: Theme.Radius.medium, style: .continuous)
                    .fill(
                        LinearGradient(colors: [tint, tint.opacity(0.78)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
            )
            .shadow(color: tint.opacity(configuration.isPressed ? 0.15 : 0.35), radius: 14, y: 6)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(Theme.Motion.quick, value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    var tint: Color = Theme.accent

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(tint)
            .frame(maxWidth: .infinity, minHeight: 48)
            .padding(.horizontal, Theme.Spacing.m)
            .background(
                RoundedRectangle(cornerRadius: Theme.Radius.medium, style: .continuous)
                    .fill(tint.opacity(configuration.isPressed ? 0.22 : 0.14))
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(Theme.Motion.quick, value: configuration.isPressed)
    }
}

struct PillButtonStyle: ButtonStyle {
    var tint: Color = Theme.accent
    var isSelected = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(isSelected ? .white : tint)
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background(
                Capsule().fill(isSelected ? tint : tint.opacity(configuration.isPressed ? 0.25 : 0.15))
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(Theme.Motion.quick, value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == PrimaryButtonStyle {
    static var fit30Primary: PrimaryButtonStyle { PrimaryButtonStyle() }
}

extension ButtonStyle where Self == SecondaryButtonStyle {
    static var fit30Secondary: SecondaryButtonStyle { SecondaryButtonStyle() }
}
