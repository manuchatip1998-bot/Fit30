//
//  WaterBottleView.swift
//  Fit30
//
//  Animated water bottle with a moving wave surface.
//

import SwiftUI

/// Sine wave that fills everything below `progress`.
struct WaveShape: Shape {
    var progress: Double
    var phase: Double
    var amplitude: Double = 6

    var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(progress, phase) }
        set {
            progress = newValue.first
            phase = newValue.second
        }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let level = rect.height * (1 - min(max(progress, 0), 1))
        let wavelength = rect.width / 1.2
        path.move(to: CGPoint(x: 0, y: rect.height))
        path.addLine(to: CGPoint(x: 0, y: level))
        var x: CGFloat = 0
        while x <= rect.width {
            let relative = Double(x / wavelength)
            let y = level + CGFloat(sin((relative + phase) * 2 * .pi) * amplitude)
            path.addLine(to: CGPoint(x: x, y: y))
            x += 2
        }
        path.addLine(to: CGPoint(x: rect.width, y: rect.height))
        path.closeSubpath()
        return path
    }
}

/// Classic bottle silhouette.
struct BottleShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        let neckWidth = w * 0.42
        let neckHeight = h * 0.12
        let shoulder = h * 0.22
        let radius = w * 0.18
        let neckX = (w - neckWidth) / 2

        var path = Path()
        path.move(to: CGPoint(x: neckX, y: 0))
        path.addLine(to: CGPoint(x: neckX + neckWidth, y: 0))
        path.addLine(to: CGPoint(x: neckX + neckWidth, y: neckHeight))
        path.addQuadCurve(to: CGPoint(x: w, y: shoulder), control: CGPoint(x: w, y: neckHeight))
        path.addLine(to: CGPoint(x: w, y: h - radius))
        path.addQuadCurve(to: CGPoint(x: w - radius, y: h), control: CGPoint(x: w, y: h))
        path.addLine(to: CGPoint(x: radius, y: h))
        path.addQuadCurve(to: CGPoint(x: 0, y: h - radius), control: CGPoint(x: 0, y: h))
        path.addLine(to: CGPoint(x: 0, y: shoulder))
        path.addQuadCurve(to: CGPoint(x: neckX, y: neckHeight), control: CGPoint(x: 0, y: neckHeight))
        path.closeSubpath()
        return path
    }
}

struct WaterBottleView: View {
    /// 0…1 of the daily goal.
    let progress: Double
    var tint: Color = Fit30Palette.water

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var displayedProgress: Double = 0

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: reduceMotion)) { timeline in
            let phase = reduceMotion ? 0 : timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 2) / 2
            ZStack {
                BottleShape()
                    .fill(Fit30Palette.surfaceElevated.opacity(0.6))

                ZStack {
                    WaveShape(progress: displayedProgress, phase: phase + 0.35, amplitude: 5)
                        .fill(tint.opacity(0.35))
                    WaveShape(progress: displayedProgress, phase: phase, amplitude: 7)
                        .fill(Fit30Palette.waterGradient)
                }
                .clipShape(BottleShape())

                BottleShape()
                    .stroke(
                        LinearGradient(colors: [.white.opacity(0.5), .white.opacity(0.1)], startPoint: .top, endPoint: .bottom),
                        lineWidth: 3
                    )

                // Glass highlight
                BottleShape()
                    .fill(
                        LinearGradient(colors: [.white.opacity(0.18), .clear], startPoint: .leading, endPoint: .center)
                    )
                    .mask(BottleShape().scale(0.9))
            }
        }
        .aspectRatio(0.55, contentMode: .fit)
        .onAppear {
            withAnimation(.spring(response: 1.2, dampingFraction: 0.8)) { displayedProgress = progress }
        }
        .onChange(of: progress) { _, newValue in
            withAnimation(.spring(response: 1.0, dampingFraction: 0.7)) { displayedProgress = newValue }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Water bottle \(Int((progress * 100).rounded())) percent full")
    }
}

#Preview("Water Bottle") {
    WaterBottleView(progress: 0.62)
        .frame(height: 280)
        .padding()
        .background(Color.black)
}
