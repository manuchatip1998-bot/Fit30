//
//  WatchWaterView.swift
//  Fit30Watch
//
//  Quick water logging. Works offline: entries are tallied locally and
//  queued to the iPhone with transferUserInfo.
//

import SwiftUI
#if canImport(WatchKit)
import WatchKit
#endif

struct WatchWaterView: View {
    @Environment(WatchWaterStore.self) private var water
    @Environment(WatchConnectivityManager.self) private var connectivity

    private var goalMl: Int { connectivity.todaySnapshot?.waterGoalMl ?? 3_750 }
    private var totalMl: Int { water.todayTotal(snapshot: connectivity.todaySnapshot) }
    private var progress: Double { goalMl > 0 ? min(Double(totalMl) / Double(goalMl), 1) : 0 }

    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                ZStack {
                    WatchRing(progress: progress, tint: Fit30Palette.water, lineWidth: 10)
                    VStack(spacing: 0) {
                        Image(systemName: "drop.fill")
                            .foregroundStyle(Fit30Palette.water)
                        Text(WatchFormat.liters(totalMl))
                            .font(.headline.monospacedDigit())
                            .contentTransition(.numericText())
                        Text("of \(WatchFormat.liters(goalMl))")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(width: 100, height: 100)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Water \(WatchFormat.liters(totalMl)) of \(WatchFormat.liters(goalMl))")

                HStack(spacing: 6) {
                    ForEach(WatchWaterStore.quickAmounts, id: \.self) { amount in
                        Button("+\(amount)") { add(amount) }
                            .font(.caption.weight(.semibold).monospacedDigit())
                            .tint(Fit30Palette.water)
                            .accessibilityLabel("Add \(amount) milliliters")
                    }
                }

                if !connectivity.isReachable {
                    Label("Will sync to iPhone", systemImage: "arrow.triangle.2.circlepath")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 4)
        }
        .containerBackground(Fit30Palette.water.gradient.opacity(0.3), for: .tabView)
    }

    private func add(_ amount: Int) {
        let now = Date.now
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
            water.add(amount, date: now)
        }
        connectivity.sendWater(amount, date: now)
        WKInterfaceDevice.current().play(totalMl >= goalMl ? .success : .click)
    }
}

#Preview {
    WatchWaterView()
        .environment(WatchWaterStore())
        .environment(WatchConnectivityManager())
}
