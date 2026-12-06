//
//  ActivityRingsView.swift
//  Fit30
//
//  Apple Fitness–style concentric progress rings.
//

import SwiftUI

struct RingData: Identifiable, Hashable {
    let id: String
    let title: String
    let progress: Double
    let color: Color
    let symbol: String
    let valueText: String

    init(id: String, title: String, progress: Double, color: Color, symbol: String, valueText: String) {
        self.id = id
        self.title = title
        self.progress = progress
        self.color = color
        self.symbol = symbol
        self.valueText = valueText
    }
}

/// A single animated ring. Progress above 1 keeps drawing (like Apple's rings).
struct ProgressRing: View {
    let progress: Double
    let color: Color
    var lineWidth: CGFloat = 18

    @State private var animatedProgress: Double = 0

    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.18), lineWidth: lineWidth)

            Circle()
                .trim(from: 0, to: max(min(animatedProgress, 1), 0.0001))
                .stroke(
                    AngularGradient(
                        colors: [color.opacity(0.75), color],
                        center: .center,
                        startAngle: .degrees(0),
                        endAngle: .degrees(360 * max(min(animatedProgress, 1), 0.01))
                    ),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .shadow(color: color.opacity(0.45), radius: animatedProgress >= 1 ? 6 : 0)

            if animatedProgress > 1 {
                Circle()
                    .trim(from: 0, to: min(animatedProgress - 1, 1))
                    .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .shadow(color: .black.opacity(0.4), radius: 3)
            }
        }
        .padding(lineWidth / 2)
        .onAppear {
            withAnimation(Theme.Motion.ring) { animatedProgress = progress }
        }
        .onChange(of: progress) { _, newValue in
            withAnimation(Theme.Motion.ring) { animatedProgress = newValue }
        }
    }
}

/// Up to four concentric rings with an optional centre view.
struct ActivityRingsView<Center: View>: View {
    let rings: [RingData]
    var lineWidth: CGFloat = 16
    var spacing: CGFloat = 4
    @ViewBuilder var center: () -> Center

    var body: some View {
        ZStack {
            ForEach(Array(rings.enumerated()), id: \.element.id) { index, ring in
                ProgressRing(progress: ring.progress, color: ring.color, lineWidth: lineWidth)
                    .padding(CGFloat(index) * (lineWidth + spacing))
            }
            center()
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilitySummary)
    }

    private var accessibilitySummary: String {
        rings.map { "\($0.title): \(Int(($0.progress * 100).rounded())) percent, \($0.valueText)" }.joined(separator: ". ")
    }
}

extension ActivityRingsView where Center == EmptyView {
    init(rings: [RingData], lineWidth: CGFloat = 16, spacing: CGFloat = 4) {
        self.init(rings: rings, lineWidth: lineWidth, spacing: spacing) { EmptyView() }
    }
}

/// Legend row shown beside the rings.
struct RingLegendRow: View {
    let ring: RingData

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Image(systemName: ring.symbol)
                .font(.caption.weight(.bold))
                .foregroundStyle(ring.color)
                .frame(width: 20)
            VStack(alignment: .leading, spacing: 0) {
                Text(ring.title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(ring.valueText)
                    .font(.subheadline.weight(.semibold).monospacedDigit())
                    .foregroundStyle(ring.color)
                    .contentTransition(.numericText())
            }
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview("Activity Rings") {
    ActivityRingsView(rings: [
        RingData(id: "workout", title: "Workout", progress: 0.7, color: Fit30Palette.workout, symbol: "flame.fill", valueText: "4/6"),
        RingData(id: "calories", title: "Calories", progress: 0.55, color: Fit30Palette.calories, symbol: "fork.knife", valueText: "1,260 kcal"),
        RingData(id: "water", title: "Water", progress: 0.4, color: Fit30Palette.water, symbol: "drop.fill", valueText: "1.5 L")
    ]) {
        Text("64").font(.largeTitle.bold())
    }
    .frame(width: 220)
    .padding()
    .background(Color.black)
}
