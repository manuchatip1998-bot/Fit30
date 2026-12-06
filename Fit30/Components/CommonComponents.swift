//
//  CommonComponents.swift
//  Fit30
//
//  Reusable building blocks shared by every feature.
//

import SwiftUI

/// Section title with an optional trailing action.
struct SectionHeader: View {
    let title: String
    var subtitle: String?
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.title3.bold())
                    .accessibilityAddTraits(.isHeader)
                if let subtitle {
                    Text(subtitle)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.accent)
            }
        }
    }
}

/// Compact metric tile: icon, value, unit and caption.
struct StatTile: View {
    let title: String
    let value: String
    var unit: String?
    let symbol: String
    var tint: Color = Theme.accent
    var caption: String?

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            HStack {
                Image(systemName: symbol)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(tint)
                    .frame(width: 30, height: 30)
                    .background(tint.opacity(0.16), in: Circle())
                Spacer()
            }
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(value)
                    .font(.title2.bold().monospacedDigit())
                    .contentTransition(.numericText())
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                if let unit {
                    Text(unit)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
            }
            Text(title)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            if let caption {
                Text(caption)
                    .font(.caption2)
                    .foregroundStyle(tint)
                    .lineLimit(2)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(padding: Theme.Spacing.s, cornerRadius: Theme.Radius.medium)
        .accessibilityElement(children: .combine)
    }
}

/// Horizontal progress bar with label and values ("Protein 96 / 180 g").
struct MacroProgressBar: View {
    let title: String
    let current: Double
    let target: Double
    var unit: String = "g"
    var tint: Color

    private var progress: Double { target > 0 ? min(current / target, 1) : 0 }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Text("\(Int(current.rounded())) / \(Int(target.rounded())) \(unit)")
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(.secondary)
                    .contentTransition(.numericText())
            }
            ProgressBar(progress: progress, tint: tint)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title): \(Int(current)) of \(Int(target)) \(unit)")
    }
}

struct ProgressBar: View {
    let progress: Double
    var tint: Color = Theme.accent
    var height: CGFloat = 8

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(tint.opacity(0.18))
                Capsule()
                    .fill(LinearGradient(colors: [tint.opacity(0.75), tint], startPoint: .leading, endPoint: .trailing))
                    .frame(width: max(proxy.size.width * min(max(progress, 0), 1), progress > 0 ? height : 0))
            }
        }
        .frame(height: height)
        .animation(Theme.Motion.spring, value: progress)
    }
}

/// Small rounded tag ("Knee friendly", "Beginner", "4 × 10").
struct TagChip: View {
    let text: String
    var symbol: String?
    var tint: Color = Theme.accent

    var body: some View {
        HStack(spacing: 4) {
            if let symbol {
                Image(systemName: symbol)
                    .imageScale(.small)
            }
            Text(text)
                .lineLimit(1)
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(tint)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(tint.opacity(0.15), in: Capsule())
    }
}

/// Coloured banner for safety information (knee / G6PD).
struct SafetyBanner: View {
    enum Kind {
        case knee, g6pd, info, warning

        var tint: Color {
            switch self {
            case .knee: Fit30Palette.warning
            case .g6pd: Fit30Palette.danger
            case .info: Fit30Palette.water
            case .warning: Fit30Palette.warning
            }
        }

        var symbol: String {
            switch self {
            case .knee: "figure.walk.motion.trianglebadge.exclamationmark"
            case .g6pd: "cross.case.fill"
            case .info: "info.circle.fill"
            case .warning: "exclamationmark.triangle.fill"
            }
        }
    }

    let kind: Kind
    let title: String
    let message: String

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.s) {
            Image(systemName: kind.symbol)
                .font(.title3)
                .foregroundStyle(kind.tint)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.bold())
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .glassCard(padding: Theme.Spacing.s, cornerRadius: Theme.Radius.medium, tint: kind.tint)
        .accessibilityElement(children: .combine)
    }
}

/// Exercise "animation" placeholder: gradient tile with an animated SF Symbol.
/// Replace with Lottie/MP4 assets later without changing call sites.
struct ExerciseMediaPlaceholder: View {
    let symbol: String
    var tint: Color = Theme.accent
    var height: CGFloat = 200
    var caption: String?

    @State private var animate = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [tint.opacity(0.55), tint.opacity(0.12), Fit30Palette.surface],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Circle()
                .fill(tint.opacity(0.25))
                .frame(width: height * 0.75)
                .scaleEffect(animate ? 1.08 : 0.92)
                .blur(radius: 18)
            Image(systemName: symbol)
                .font(.system(size: height * 0.38, weight: .medium))
                .foregroundStyle(.white)
                .symbolEffect(.bounce, options: .repeating.speed(0.5), value: animate)
                .shadow(color: tint.opacity(0.6), radius: 12)
            if let caption {
                VStack {
                    Spacer()
                    Text(caption)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.8))
                        .padding(.bottom, Theme.Spacing.s)
                }
            }
        }
        .frame(height: height)
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous))
        .onAppear {
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) { animate = true }
        }
        .accessibilityHidden(true)
    }
}

/// Circular badge for scores (Daily Score, Sleep Score).
struct ScoreGauge: View {
    let score: Int
    var maxScore: Int = 100
    var tint: Color = Theme.accent
    var lineWidth: CGFloat = 10
    var label: String?

    var body: some View {
        ZStack {
            ProgressRing(progress: Double(score) / Double(max(maxScore, 1)), color: tint, lineWidth: lineWidth)
            VStack(spacing: 0) {
                Text("\(score)")
                    .font(.title.bold().monospacedDigit())
                    .contentTransition(.numericText())
                if let label {
                    Text(label)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(label ?? "Score") \(score) of \(maxScore)")
    }
}

/// Numeric text field row used in forms (weight, measurements…).
struct NumberFieldRow: View {
    let title: String
    @Binding var value: Double?
    var unit: String
    var symbol: String?

    var body: some View {
        HStack {
            if let symbol {
                Image(systemName: symbol)
                    .foregroundStyle(Theme.accent)
                    .frame(width: 24)
            }
            Text(title)
            Spacer()
            TextField("—", value: $value, format: .number.precision(.fractionLength(0...1)))
                .multilineTextAlignment(.trailing)
                .keyboardType(.decimalPad)
                .frame(maxWidth: 100)
                .monospacedDigit()
            Text(unit)
                .foregroundStyle(.secondary)
                .frame(width: 32, alignment: .leading)
        }
    }
}

#Preview("Components") {
    ScrollView {
        VStack(spacing: 16) {
            SectionHeader(title: "Today", subtitle: "Day 3 · Legs", actionTitle: "See all") {}
            HStack {
                StatTile(title: "Weight", value: "94.2", unit: "kg", symbol: "scalemass.fill")
                StatTile(title: "Streak", value: "5", unit: "days", symbol: "flame.fill", tint: Fit30Palette.danger)
            }
            MacroProgressBar(title: "Protein", current: 96, target: 180, tint: Fit30Palette.protein)
            HStack { TagChip(text: "Knee friendly", symbol: "checkmark"); TagChip(text: "4 × 10", tint: .blue) }
            SafetyBanner(kind: .g6pd, title: "G6PD", message: "Avoid fava beans and check supplements with your doctor.")
            ExerciseMediaPlaceholder(symbol: "figure.strengthtraining.traditional", caption: "Animation placeholder")
            ScoreGauge(score: 72, label: "Score").frame(width: 100)
        }
        .padding()
    }
    .fit30ScreenBackground()
    .preferredColorScheme(.dark)
}
