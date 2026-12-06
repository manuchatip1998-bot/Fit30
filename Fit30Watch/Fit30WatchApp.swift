//
//  Fit30WatchApp.swift
//  Fit30Watch
//
//  Apple Watch companion: today's rings, workout timer with live heart rate,
//  rest timer, and quick water logging that works offline.
//

import SwiftUI

@main
struct Fit30WatchApp: App {
    @State private var connectivity = WatchConnectivityManager()
    @State private var workout = WorkoutManager()
    @State private var water = WatchWaterStore()
    @State private var restTimer = RestTimer()
    @State private var heartRate = HeartRateMonitor()

    var body: some Scene {
        WindowGroup {
            WatchRootView()
                .environment(connectivity)
                .environment(workout)
                .environment(water)
                .environment(restTimer)
                .environment(heartRate)
                .tint(Fit30Palette.orange)
                .task {
                    connectivity.activate()
                    let connectivity = connectivity
                    workout.onSummary = { summary in
                        connectivity.sendWorkoutSummary(summary)
                    }
                }
        }
    }
}
