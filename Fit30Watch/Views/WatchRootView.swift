//
//  WatchRootView.swift
//  Fit30Watch
//
//  Vertical pages: Today · Workout · Water · Heart Rate.
//

import SwiftUI

struct WatchRootView: View {
    enum Page: Hashable {
        case today, workout, water, heartRate
    }

    @Environment(WorkoutManager.self) private var workout
    @State private var page: Page = .today

    var body: some View {
        TabView(selection: $page) {
            WatchTodayView()
                .tag(Page.today)
            WatchWorkoutView()
                .tag(Page.workout)
            WatchWaterView()
                .tag(Page.water)
            WatchHeartRateView()
                .tag(Page.heartRate)
        }
        .tabViewStyle(.verticalPage)
        .onChange(of: workout.state) { _, newState in
            // Jump to the workout page whenever a session starts or finishes.
            if newState == .running || newState == .ended { page = .workout }
        }
    }
}

#Preview {
    WatchRootView()
        .environment(WatchConnectivityManager())
        .environment(WorkoutManager())
        .environment(WatchWaterStore())
        .environment(RestTimer())
        .environment(HeartRateMonitor())
}
