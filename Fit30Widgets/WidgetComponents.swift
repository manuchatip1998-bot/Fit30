//
//  WidgetComponents.swift
//  Fit30Widgets
//
//  Small visual building blocks shared by the Fit30 widgets.
//

import SwiftUI
import WidgetKit

/// Circular progress ring in the Apple Fitness style.
struct WidgetRing: View {
    let progress: Double
    let tint: Color
    var lineWidth: CGFloat = 10

    var body: some View {
        ZStack {
            Circle()
                .stroke(tint.opacity(0.2), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: max(min(progress, 1), 0.001))
                .stroke(
                    AngularGradient(colors: [tint.opacity(0.7), tint], center: .center),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
        }
        .padding(lineWidth / 2)
    }
}

/// Thin horizontal progress bar.
struct WidgetBar: View {
    let progress: Double
    let tint: Color
    var height: CGFloat = 6

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(tint.opacity(0.2))
                Capsule()
                    .fill(tint)
                    .frame(width: max(proxy.size.width * min(max(progress, 0), 1), progress > 0 ? height : 0))
            }
        }
        .frame(height: height)
    }
}

/// Dark background with a soft orange glow used by every home-screen widget.
struct WidgetBackgroundView: View {
    var glow: Color = Fit30Palette.orange

    var body: some View {
        ZStack {
            Fit30Palette.background
            RadialGradient(colors: [glow.opacity(0.28), .clear], center: .topLeading, startRadius: 4, endRadius: 220)
        }
    }
}

/// Header row: SF Symbol + caption.
struct WidgetHeader: View {
    let title: String
    let symbol: String
    let tint: Color

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: symbol)
                .font(.caption.weight(.bold))
                .foregroundStyle(tint)
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
    }
}

enum WidgetFormat {
    /// "1.75 L"
    static func liters(_ ml: Int) -> String {
        String(format: "%.2f L", Double(ml) / 1000)
    }

    /// "1.8" (one decimal, for compact lock-screen text)
    static func litersShort(_ ml: Int) -> String {
        String(format: "%.1f", Double(ml) / 1000)
    }

    static func percent(_ value: Double) -> String {
        "\(Int((min(max(value, 0), 1) * 100).rounded()))%"
    }

    static func number(_ value: Int) -> String {
        value.formatted(.number.grouping(.automatic))
    }
}

extension View {
    /// Standard Fit30 widget background (ignored on the lock screen).
    func fit30WidgetBackground(glow: Color = Fit30Palette.orange) -> some View {
        containerBackground(for: .widget) {
            WidgetBackgroundView(glow: glow)
        }
    }
}
