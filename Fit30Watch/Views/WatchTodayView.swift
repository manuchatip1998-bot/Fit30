//
//  WatchTodayView.swift
//  Fit30Watch
//

import SwiftUI

struct WatchTodayView: View {
    @Environment(WatchConnectivityManager.self) private var connectivity
    @Environment(WatchWaterStore.self) private var water

    var body: some View {
        ScrollView {
            if let snapshot = connectivity.todaySnapshot {
                content(snapshot)
            } else {
                emptyState
            }
        }
        .navigationTitle("Fit30")
        .containerBackground(Fit30Palette.orange.gradient.opacity(0.35), for: .tabView)
    }

    private func content(_ snapshot: Fit30Snapshot) -> some View {
        let waterMl = water.todayTotal(snapshot: snapshot)
        let waterProgress = snapshot.waterGoalMl > 0 ? min(Double(waterMl) / Double(snapshot.waterGoalMl), 1) : 0

        return VStack(spacing: 10) {
            HStack(alignment: .center, spacing: 10) {
                WatchRingStack(
                    workout: snapshot.exerciseProgress,
                    calories: snapshot.calorieProgress,
                    water: waterProgress,
                    lineWidth: 8
                )
                .frame(width: 84, height: 84)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Day \(snapshot.dayNumber)/\(snapshot.totalDays)")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                    Label(snapshot.workoutFocus, systemImage: snapshot.workoutSymbol)
                        .font(.headline)
                        .foregroundStyle(Fit30Palette.orange)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Text(snapshot.workoutCompleted ? "Done ✓" : "\(snapshot.exercisesCompleted)/\(snapshot.exercisesTotal) exercises")
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(snapshot.workoutCompleted ? Fit30Palette.success : .secondary)
                }
                Spacer(minLength: 0)
            }

            VStack(spacing: 6) {
                WatchMetric(title: "kcal left", value: "\(snapshot.caloriesRemaining)", symbol: "flame.fill", tint: Fit30Palette.calories)
                WatchMetric(title: "water of \(WatchFormat.liters(snapshot.waterGoalMl))", value: WatchFormat.liters(waterMl), symbol: "drop.fill", tint: Fit30Palette.water)
                WatchMetric(title: "day streak", value: "\(snapshot.streak)", symbol: "flame.circle.fill", tint: Fit30Palette.danger)
                WatchMetric(title: "daily score", value: "\(snapshot.dailyScore)", symbol: "star.fill", tint: Fit30Palette.carbs)
            }

            if let synced = connectivity.lastSyncDate {
                Text("Synced \(synced.formatted(.relative(presentation: .named)))")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.horizontal, 4)
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "iphone.and.arrow.forward")
                .font(.title2)
                .foregroundStyle(Fit30Palette.orange)
            Text("Open Fit30 on your iPhone to sync today's plan.")
                .font(.footnote)
                .multilineTextAlignment(.center)
            Button("Sync Now") { connectivity.requestSnapshot() }
                .tint(Fit30Palette.orange)
        }
        .padding()
    }
}

#Preview {
    WatchTodayView()
        .environment(WatchConnectivityManager())
        .environment(WatchWaterStore())
}
