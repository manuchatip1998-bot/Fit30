//
//  ConfettiView.swift
//  Fit30
//
//  Lightweight Canvas-based confetti + the global celebration overlay.
//

import SwiftUI

struct ConfettiView: View {
    /// Change this value to fire a new burst.
    let trigger: Int
    var particleCount = 120
    var duration: TimeInterval = 3.2

    private struct Particle {
        let x: Double
        let speed: Double
        let drift: Double
        let spin: Double
        let size: Double
        let color: Color
        let delay: Double
        let isCircle: Bool
    }

    @State private var particles: [Particle] = []
    @State private var start: Date?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let colors: [Color] = [
        Fit30Palette.orange, Fit30Palette.orangeLight, Fit30Palette.carbs,
        Fit30Palette.water, Fit30Palette.protein, Fit30Palette.steps, .white
    ]

    var body: some View {
        TimelineView(.animation(paused: start == nil)) { timeline in
            Canvas { context, size in
                guard let start else { return }
                let elapsed = timeline.date.timeIntervalSince(start)
                for particle in particles {
                    let t = elapsed - particle.delay
                    guard t > 0 else { continue }
                    let progress = t / duration
                    guard progress < 1 else { continue }
                    let x = particle.x * size.width + sin(t * 3 + particle.drift) * 30 * particle.drift
                    let y = -20 + t * particle.speed * size.height * 0.45 + 0.5 * 220 * t * t
                    let opacity = 1 - max(progress - 0.7, 0) / 0.3
                    var inner = context
                    inner.opacity = opacity
                    inner.translateBy(x: x, y: y)
                    inner.rotate(by: .radians(t * particle.spin))
                    let rect = CGRect(x: -particle.size / 2, y: -particle.size / 2, width: particle.size, height: particle.size * (particle.isCircle ? 1 : 0.5))
                    let path = particle.isCircle ? Path(ellipseIn: rect) : Path(rect)
                    inner.fill(path, with: .color(particle.color))
                }
            }
        }
        .allowsHitTesting(false)
        .onChange(of: trigger) { _, _ in fire() }
        .onAppear { if trigger > 0 { fire() } }
        .accessibilityHidden(true)
    }

    private func fire() {
        guard !reduceMotion else { return }
        particles = (0..<particleCount).map { _ in
            Particle(
                x: .random(in: 0...1),
                speed: .random(in: 0.6...1.4),
                drift: .random(in: 0.2...1.5),
                spin: .random(in: -8...8),
                size: .random(in: 6...12),
                color: Self.colors.randomElement() ?? .orange,
                delay: .random(in: 0...0.35),
                isCircle: Bool.random()
            )
        }
        start = .now
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(duration + 0.5))
            start = nil
        }
    }
}

/// Global overlay driven by `AppContainer.celebration`.
struct CelebrationOverlay: View {
    @Environment(AppContainer.self) private var container
    @State private var burst = 0

    var body: some View {
        ZStack(alignment: .top) {
            ConfettiView(trigger: burst)
                .ignoresSafeArea()

            if let celebration = container.celebration {
                HStack(spacing: Theme.Spacing.s) {
                    Image(systemName: celebration.symbol)
                        .font(.title2)
                        .foregroundStyle(Theme.accent)
                        .symbolEffect(.bounce, value: burst)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(celebration.title)
                            .font(.headline)
                        Text(celebration.message)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 0)
                    Button {
                        withAnimation(Theme.Motion.spring) { container.celebration = nil }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                    }
                    .accessibilityLabel("Dismiss")
                }
                .glassCard(tint: Theme.accent)
                .padding(.horizontal)
                .padding(.top, Theme.Spacing.xs)
                .transition(.move(edge: .top).combined(with: .opacity))
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isStaticText)
            }
        }
        .animation(Theme.Motion.bouncy, value: container.celebration)
        .onChange(of: container.celebration) { _, newValue in
            guard let newValue else { return }
            burst += 1
            let id = newValue.id
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(4))
                if container.celebration?.id == id {
                    withAnimation(Theme.Motion.spring) { container.celebration = nil }
                }
            }
        }
    }
}

#Preview("Confetti") {
    ConfettiView(trigger: 1)
        .background(Color.black)
}
