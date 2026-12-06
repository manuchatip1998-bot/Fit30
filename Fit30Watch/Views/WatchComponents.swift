//
//  WatchComponents.swift
//  Fit30Watch
//

import SwiftUI

/// Apple Fitness–style ring sized for the watch.
struct WatchRing: View {
    let progress: Double
    let tint: Color
    var lineWidth: CGFloat = 9

    var body: some View {
        ZStack {
            Circle()
                .stroke(tint.opacity(0.22), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: max(min(progress, 1), 0.001))
                .stroke(
                    AngularGradient(colors: [tint.opacity(0.7), tint], center: .center),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.spring(response: 0.8, dampingFraction: 0.8), value: progress)
        }
        .padding(lineWidth / 2)
    }
}

/// Concentric rings: workout (outer), calories, water (inner).
struct WatchRingStack: View {
    let workout: Double
    let calories: Double
    let water: Double
    var lineWidth: CGFloat = 9

    var body: some View {
        ZStack {
            WatchRing(progress: workout, tint: Fit30Palette.workout, lineWidth: lineWidth)
            WatchRing(progress: calories, tint: Fit30Palette.calories, lineWidth: lineWidth)
                .padding(lineWidth + 2)
            WatchRing(progress: water, tint: Fit30Palette.water, lineWidth: lineWidth)
                .padding((lineWidth + 2) * 2)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(
            "Workout \(WatchFormat.percent(workout)), calories \(WatchFormat.percent(calories)), water \(WatchFormat.percent(water))"
        )
    }
}

/// Small labelled metric used in lists.
struct WatchMetric: View {
    let title: String
    let value: String
    let symbol: String
    let tint: Color

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: symbol)
                .foregroundStyle(tint)
                .frame(width: 18)
            VStack(alignment: .leading, spacing: 0) {
                Text(value)
                    .font(.headline.monospacedDigit())
                    .contentTransition(.numericText())
                Text(title)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title) \(value)")
    }
}

enum WatchFormat {
    static func clock(_ interval: TimeInterval) -> String {
        let total = max(Int(interval), 0)
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        let seconds = total % 60
        return hours > 0
            ? String(format: "%d:%02d:%02d", hours, minutes, seconds)
            : String(format: "%02d:%02d", minutes, seconds)
    }

    static func percent(_ value: Double) -> String {
        "\(Int((min(max(value, 0), 1) * 100).rounded())) percent"
    }

    static func liters(_ ml: Int) -> String {
        String(format: "%.2f L", Double(ml) / 1000)
    }

    static func bpm(_ value: Double) -> String {
        value > 0 ? "\(Int(value.rounded()))" : "--"
    }
}
