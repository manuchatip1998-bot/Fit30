//
//  RootView.swift
//  Fit30
//
//  Tab bar: Dashboard · Workout · Nutrition · Progress · Profile.
//

import SwiftUI

struct RootView: View {
    @Environment(AppContainer.self) private var container
    @State private var showOnboarding = false

    var body: some View {
        @Bindable var container = container

        TabView(selection: $container.selectedTab) {
            Tab("Today", systemImage: "flame.fill", value: AppTab.dashboard) {
                DashboardScreen()
            }
            Tab("Workout", systemImage: "dumbbell.fill", value: AppTab.workout) {
                WorkoutProgramScreen()
            }
            Tab("Nutrition", systemImage: "fork.knife", value: AppTab.nutrition) {
                NutritionScreen()
            }
            Tab("Progress", systemImage: "chart.xyaxis.line", value: AppTab.progress) {
                ProgressScreen()
            }
            Tab("Profile", systemImage: "person.crop.circle.fill", value: AppTab.profile) {
                ProfileScreen()
            }
        }
        .overlay { CelebrationOverlay() }
        .sensoryFeedback(.selection, trigger: container.selectedTab)
        .onAppear {
            showOnboarding = !container.profile.hasCompletedOnboarding
            container.refreshSharedSnapshot()
        }
        .fullScreenCover(isPresented: $showOnboarding) {
            OnboardingView {
                showOnboarding = false
                container.rescheduleNotifications()
                container.notifyDataChanged()
            }
        }
    }
}

#Preview("Root") {
    RootView()
        .environment(AppContainer.preview())
        .preferredColorScheme(.dark)
}
