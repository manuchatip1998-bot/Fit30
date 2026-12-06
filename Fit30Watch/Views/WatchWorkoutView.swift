//
//  WatchWorkoutView.swift
//  Fit30Watch
//
//  Workout timer: start/pause/end, elapsed time, live heart rate & kcal,
//  rest timer presets (60/90/120 s) with a haptic when rest is over.
//

import SwiftUI

struct WatchWorkoutView: View {
    @Environment(WorkoutManager.self) private var workout
    @Environment(WatchConnectivityManager.self) private var connectivity
    @Environment(RestTimer.self) private var restTimer

    var body: some View {
        Group {
            switch workout.state {
            case .idle:
                startView
            case .ended:
                summaryView
            default:
                activeView
            }
        }
        .containerBackground(Fit30Palette.orange.gradient.opacity(0.25), for: .tabView)
    }

    // MARK: Idle

    private var startView: some View {
        let snapshot = connectivity.todaySnapshot
        return ScrollView {
            VStack(spacing: 10) {
                Image(systemName: snapshot?.workoutSymbol ?? "dumbbell.fill")
                    .font(.system(size: 34))
                    .foregroundStyle(Fit30Palette.orange)
                    .symbolEffect(.pulse)
                    .accessibilityHidden(true)
                Text(snapshot?.workoutTitle ?? "Today's Workout")
                    .font(.headline)
                    .multilineTextAlignment(.center)
                if let snapshot {
                    Text("Day \(snapshot.dayNumber) · \(snapshot.exercisesTotal) exercises")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Button {
                    Task {
                        await workout.start(
                            focus: snapshot?.workoutFocus ?? "Push",
                            dayNumber: snapshot?.dayNumber
                        )
                    }
                } label: {
                    Label("Start", systemImage: "play.fill")
                        .frame(maxWidth: .infinity)
                }
                .tint(Fit30Palette.orange)
                .accessibilityHint("Starts a workout session with live heart rate")

                if let error = workout.errorMessage {
                    Text(error)
                        .font(.caption2)
                        .foregroundStyle(Fit30Palette.danger)
                        .multilineTextAlignment(.center)
                }
            }
            .padding(.horizontal, 4)
        }
    }

    // MARK: Active

    private var activeView: some View {
        ScrollView {
            VStack(spacing: 8) {
                TimelineView(.periodic(from: workout.startDate ?? .now, by: 1)) { context in
                    Text(WatchFormat.clock(workout.elapsedTime(at: context.date)))
                        .font(.system(size: 34, weight: .semibold, design: .rounded).monospacedDigit())
                        .foregroundStyle(workout.state == .paused ? .secondary : Fit30Palette.orange)
                        .accessibilityLabel("Elapsed time \(WatchFormat.clock(workout.elapsedTime(at: context.date)))")
                }

                HStack {
                    WatchMetric(title: "BPM", value: WatchFormat.bpm(workout.heartRate), symbol: "heart.fill", tint: Fit30Palette.heart)
                    WatchMetric(title: "kcal", value: "\(Int(workout.activeEnergy))", symbol: "flame.fill", tint: Fit30Palette.calories)
                }

                if restTimer.isRunning {
                    restCountdown
                } else {
                    restPresets
                }

                HStack(spacing: 8) {
                    Button {
                        workout.togglePause()
                    } label: {
                        Image(systemName: workout.state == .paused ? "play.fill" : "pause.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .tint(Fit30Palette.warning)
                    .accessibilityLabel(workout.state == .paused ? "Resume workout" : "Pause workout")

                    Button(role: .destructive) {
                        restTimer.cancel()
                        workout.end()
                    } label: {
                        Image(systemName: "stop.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .tint(Fit30Palette.danger)
                    .accessibilityLabel("End workout")
                }
                .disabled(workout.state == .ending || workout.state == .starting)
            }
            .padding(.horizontal, 4)
        }
    }

    private var restPresets: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Rest timer")
                .font(.caption2)
                .foregroundStyle(.secondary)
            HStack(spacing: 6) {
                ForEach(RestTimer.presets, id: \.self) { seconds in
                    Button("\(seconds)s") { restTimer.start(seconds: seconds) }
                        .font(.caption.weight(.semibold).monospacedDigit())
                        .tint(Fit30Palette.orange)
                        .accessibilityLabel("Start \(seconds) second rest")
                }
            }
        }
    }

    private var restCountdown: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            HStack(spacing: 10) {
                ZStack {
                    WatchRing(progress: restTimer.progress(at: context.date), tint: Fit30Palette.water, lineWidth: 5)
                    Text("\(Int(restTimer.remaining(at: context.date).rounded(.up)))")
                        .font(.caption.weight(.bold).monospacedDigit())
                }
                .frame(width: 44, height: 44)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Resting")
                        .font(.caption.weight(.semibold))
                    HStack(spacing: 4) {
                        Button("+15") { restTimer.addTime(15) }
                        Button("Skip") { restTimer.cancel() }
                    }
                    .font(.caption2)
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Rest, \(Int(restTimer.remaining(at: context.date).rounded(.up))) seconds remaining")
        }
    }

    // MARK: Summary

    private var summaryView: some View {
        ScrollView {
            VStack(spacing: 8) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.largeTitle)
                    .foregroundStyle(Fit30Palette.success)
                    .accessibilityHidden(true)
                Text("Workout Complete")
                    .font(.headline)
                if let summary = workout.lastSummary {
                    WatchMetric(title: "duration", value: WatchFormat.clock(summary.duration), symbol: "timer", tint: Fit30Palette.orange)
                    WatchMetric(title: "active kcal", value: "\(Int(summary.activeCalories))", symbol: "flame.fill", tint: Fit30Palette.calories)
                    WatchMetric(title: "avg BPM", value: WatchFormat.bpm(summary.averageHeartRate ?? 0), symbol: "heart.fill", tint: Fit30Palette.heart)
                    WatchMetric(title: "max BPM", value: WatchFormat.bpm(summary.maxHeartRate ?? 0), symbol: "bolt.heart.fill", tint: Fit30Palette.heart)
                }
                if let error = workout.errorMessage {
                    Text(error)
                        .font(.caption2)
                        .foregroundStyle(Fit30Palette.danger)
                }
                Button("Done") { workout.dismissSummary() }
                    .tint(Fit30Palette.orange)
            }
            .padding(.horizontal, 4)
        }
    }
}

#Preview {
    WatchWorkoutView()
        .environment(WorkoutManager())
        .environment(WatchConnectivityManager())
        .environment(RestTimer())
}
