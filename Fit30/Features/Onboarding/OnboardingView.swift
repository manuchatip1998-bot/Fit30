//
//  OnboardingView.swift
//  Fit30
//
//  First-launch tour: welcome → profile → safety → permissions → start date.
//

import SwiftUI

struct OnboardingView: View {
    @Environment(AppContainer.self) private var container
    let onFinish: () -> Void

    @State private var page = 0
    @State private var acceptedDisclaimer = false
    @State private var healthConnected = false
    @State private var notificationsEnabled = false
    @State private var startOption: StartOption = .thisWeek
    @State private var name = ""
    @State private var weight: Double = 95
    @State private var goalWeight: Double = 75

    private let pageCount = 5

    init(onFinish: @escaping () -> Void) {
        self.onFinish = onFinish
    }

    enum StartOption: String, CaseIterable, Identifiable {
        case thisWeek, today, nextMonday

        var id: String { rawValue }

        var title: String {
            switch self {
            case .thisWeek: "This week (from Monday)"
            case .today: "Today"
            case .nextMonday: "Next Monday"
            }
        }

        var date: Date {
            switch self {
            case .thisWeek: Date.now.startOfWeekMonday()
            case .today: Date.now.startOfDay
            case .nextMonday: Date.now.startOfWeekMonday().adding(days: 7)
            }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $page) {
                welcome.tag(0)
                profilePage.tag(1)
                safetyPage.tag(2)
                permissionsPage.tag(3)
                startPage.tag(4)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(Theme.Motion.spring, value: page)

            footer
        }
        .background(Theme.screenBackground)
        .preferredColorScheme(.dark)
        .onAppear {
            let profile = container.profile
            name = profile.name == "Athlete" ? "" : profile.name
            weight = profile.currentWeightKg
            goalWeight = profile.goalWeightKg
        }
        .sensoryFeedback(.selection, trigger: page)
    }

    // MARK: Pages

    private var welcome: some View {
        OnboardingPage(symbol: "flame.fill", tint: Theme.accent, title: "Welcome to Fit30", subtitle: "Lose fat. Build muscle. 30 days.") {
            VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                feature("dumbbell.fill", "30-day dumbbell program with automatic progressive overload")
                feature("fork.knife", "30 high-protein meal plans · 2,200–2,400 kcal")
                feature("drop.fill", "Water, sleep, weight and body measurements")
                feature("applewatch", "Apple Health, Apple Watch and widgets")
                feature("trophy.fill", "Streaks, XP, levels and badges")
            }
        }
    }

    private var profilePage: some View {
        OnboardingPage(symbol: "person.crop.circle.fill", tint: Fit30Palette.water, title: "Your Profile", subtitle: "28 y · Male · 183 cm — you can edit everything later in Profile.") {
            VStack(spacing: Theme.Spacing.s) {
                TextField("Your name", text: $name)
                    .textInputAutocapitalization(.words)
                    .padding()
                    .background(Fit30Palette.surfaceElevated, in: RoundedRectangle(cornerRadius: Theme.Radius.small, style: .continuous))
                Stepper(value: $weight, in: 40...250, step: 0.5) {
                    LabeledContent("Current weight", value: "\(weight.formatted(decimals: 1)) kg")
                }
                Stepper(value: $goalWeight, in: 40...200, step: 0.5) {
                    LabeledContent("Goal weight", value: "\(goalWeight.formatted(decimals: 1)) kg")
                }
                LabeledContent("Goal waist", value: "\(Int(container.profile.goalWaistCm)) cm")
                LabeledContent("Equipment", value: "Bench · Dumbbells · Bar · Mat")
                    .font(.subheadline)
            }
        }
    }

    private var safetyPage: some View {
        OnboardingPage(symbol: "cross.case.fill", tint: Fit30Palette.danger, title: "Built Around Your Health", subtitle: "G6PD deficiency and knee injury are on your profile.") {
            VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                SafetyBanner(kind: .knee, title: "Knee friendly", message: "No jumping, no burpees, squats stop at bench height and every leg exercise has an alternative.")
                SafetyBanner(kind: .g6pd, title: "G6PD safe", message: "No fava beans in any meal. Supplements always show a safety warning first.")
                Toggle(isOn: $acceptedDisclaimer) {
                    Text("I understand Fit30 gives general fitness information, not medical advice, and I'll check with my doctor before starting.")
                        .font(.footnote)
                }
                .tint(Theme.accent)
            }
        }
    }

    private var permissionsPage: some View {
        OnboardingPage(symbol: "bell.badge.fill", tint: Fit30Palette.sleep, title: "Stay on Track", subtitle: "Optional — everything works offline without these.") {
            VStack(spacing: Theme.Spacing.s) {
                Button {
                    Task {
                        do {
                            try await container.health.requestAuthorization()
                            container.profile.healthKitEnabled = true
                            container.profileRepository.save()
                            healthConnected = true
                        } catch {
                            healthConnected = false
                        }
                    }
                } label: {
                    Label(healthConnected ? "Apple Health connected" : "Connect Apple Health", systemImage: healthConnected ? "checkmark.circle.fill" : "heart.fill")
                }
                .buttonStyle(SecondaryButtonStyle(tint: Fit30Palette.heart))
                .disabled(healthConnected || !container.health.isAvailable)

                Button {
                    Task { notificationsEnabled = await container.notifications.requestAuthorization() }
                } label: {
                    Label(notificationsEnabled ? "Reminders enabled" : "Enable reminders", systemImage: notificationsEnabled ? "checkmark.circle.fill" : "bell.fill")
                }
                .buttonStyle(SecondaryButtonStyle(tint: Fit30Palette.sleep))
                .disabled(notificationsEnabled)

                Text("Reminders: workout, meals, water every 2 h, bedtime wind-down and a Sunday weekly review.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var startPage: some View {
        OnboardingPage(symbol: "calendar.badge.clock", tint: Fit30Palette.steps, title: "When do we start?", subtitle: "The split follows the weekday: Mon Push · Tue Pull · Wed Legs · Thu Cardio · Fri Upper · Sat Full Body · Sun Recovery.") {
            VStack(spacing: Theme.Spacing.xs) {
                ForEach(StartOption.allCases) { option in
                    Button {
                        startOption = option
                    } label: {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(option.title).font(.headline)
                                Text("Day 1: \(option.date.formatted(.dateTime.weekday(.wide).day().month()))")
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: startOption == option ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(startOption == option ? Theme.accent : .secondary)
                        }
                        .padding()
                        .background(Fit30Palette.surfaceElevated, in: RoundedRectangle(cornerRadius: Theme.Radius.medium, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(startOption == option ? .isSelected : [])
                }
            }
        }
    }

    private var footer: some View {
        VStack(spacing: Theme.Spacing.s) {
            HStack(spacing: 6) {
                ForEach(0..<pageCount, id: \.self) { index in
                    Capsule()
                        .fill(index == page ? Theme.accent : Color.white.opacity(0.2))
                        .frame(width: index == page ? 22 : 8, height: 8)
                }
            }
            .animation(Theme.Motion.spring, value: page)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Page \(page + 1) of \(pageCount)")

            Button {
                if page < pageCount - 1 {
                    page += 1
                } else {
                    finish()
                }
            } label: {
                Text(page < pageCount - 1 ? "Continue" : "Start Fit30")
            }
            .buttonStyle(.fit30Primary)
            .disabled(page == 2 && !acceptedDisclaimer)

            if page > 0 {
                Button("Back") { page -= 1 }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
    }

    private func feature(_ symbol: String, _ text: String) -> some View {
        Label {
            Text(text).font(.subheadline)
        } icon: {
            Image(systemName: symbol).foregroundStyle(Theme.accent)
        }
    }

    private func finish() {
        let profile = container.profile
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty { profile.name = trimmed }
        if abs(weight - profile.currentWeightKg) > 0.01 {
            profile.currentWeightKg = weight
            container.measurementRepository.add(BodyMeasurement(date: .now, weightKg: weight))
        }
        if container.measurementRepository.all().isEmpty {
            container.measurementRepository.add(BodyMeasurement(date: .now, weightKg: weight, waistCm: profile.startWaistCm))
        }
        profile.startWeightKg = max(profile.startWeightKg, weight)
        profile.goalWeightKg = goalWeight
        profile.programStartDate = startOption.date
        profile.hasCompletedOnboarding = true
        profile.updatedAt = .now
        container.profileRepository.save()
        onFinish()
    }
}

/// Shared layout for onboarding pages.
private struct OnboardingPage<Content: View>: View {
    let symbol: String
    let tint: Color
    let title: String
    let subtitle: String
    @ViewBuilder var content: () -> Content

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.l) {
                Image(systemName: symbol)
                    .font(.system(size: 64, weight: .semibold))
                    .foregroundStyle(tint.gradient)
                    .symbolEffect(.bounce, value: title)
                    .padding(.top, Theme.Spacing.xxl)
                    .accessibilityHidden(true)
                VStack(spacing: Theme.Spacing.xs) {
                    Text(title)
                        .font(.largeTitle.bold())
                        .multilineTextAlignment(.center)
                    Text(subtitle)
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                content()
                    .glassCard()
            }
            .padding(.horizontal)
        }
    }
}

#Preview("Onboarding") {
    OnboardingView {}
        .environment(AppContainer.preview(seeded: false))
}
