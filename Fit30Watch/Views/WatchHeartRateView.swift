//
//  WatchHeartRateView.swift
//  Fit30Watch
//
//  Live heart rate during a workout, otherwise the latest Health sample.
//

import SwiftUI

struct WatchHeartRateView: View {
    @Environment(WorkoutManager.self) private var workout
    @Environment(HeartRateMonitor.self) private var monitor

    private var bpm: Double {
        workout.isActive ? workout.heartRate : (monitor.latestBPM ?? 0)
    }

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: "heart.fill")
                .font(.system(size: 36))
                .foregroundStyle(Fit30Palette.heart)
                .symbolEffect(.pulse, isActive: workout.isActive)
                .accessibilityHidden(true)

            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(WatchFormat.bpm(bpm))
                    .font(.system(size: 44, weight: .semibold, design: .rounded).monospacedDigit())
                    .contentTransition(.numericText())
                Text("BPM")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(bpm > 0 ? "Heart rate \(Int(bpm)) beats per minute" : "Heart rate unavailable")

            if workout.isActive {
                HStack {
                    WatchMetric(title: "avg", value: WatchFormat.bpm(workout.averageHeartRate), symbol: "waveform.path.ecg", tint: Fit30Palette.heart)
                    WatchMetric(title: "max", value: WatchFormat.bpm(workout.maxHeartRate), symbol: "bolt.heart.fill", tint: Fit30Palette.heart)
                }
            } else if let date = monitor.sampleDate {
                Text("Last reading \(date.formatted(.relative(presentation: .named)))")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            } else {
                Text("Start a workout for live heart rate.")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.horizontal, 4)
        .containerBackground(Fit30Palette.heart.gradient.opacity(0.25), for: .tabView)
        .task {
            await monitor.requestAuthorization()
            // Refresh the resting reading every minute while the page is visible.
            while !Task.isCancelled {
                if !workout.isActive { await monitor.refresh() }
                try? await Task.sleep(for: .seconds(60))
            }
        }
    }
}

#Preview {
    WatchHeartRateView()
        .environment(WorkoutManager())
        .environment(HeartRateMonitor())
}
