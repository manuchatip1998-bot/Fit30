//
//  WorkoutProgramScreen.swift
//  Fit30
//
//  Tab root: the full 30-day program grouped by week.
//

import SwiftUI

struct WorkoutProgramScreen: View {
    @Environment(AppContainer.self) private var container

    init() {}

    var body: some View {
        WorkoutProgramView(viewModel: WorkoutProgramViewModel(container: container))
    }
}

struct WorkoutProgramView: View {
    @Environment(AppContainer.self) private var container
    @State private var viewModel: WorkoutProgramViewModel
    @State private var hasScrolledToToday = false

    init(viewModel: WorkoutProgramViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: Theme.Spacing.m) {
                        header
                        kneeCard
                        ForEach(viewModel.sections) { section in
                            weekHeader(section)
                                .padding(.top, Theme.Spacing.s)
                            ForEach(section.rows) { row in
                                NavigationLink(value: row.day.dayNumber) {
                                    WorkoutDayRowView(row: row)
                                }
                                .buttonStyle(.plain)
                                .id(row.day.dayNumber)
                            }
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.m)
                    .padding(.bottom, Theme.Spacing.xxl)
                }
                .fit30ScreenBackground()
                .navigationTitle("30-Day Program")
                .navigationDestination(for: Int.self) { day in
                    WorkoutDayScreen(dayNumber: day)
                }
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            withAnimation(Theme.Motion.spring) {
                                proxy.scrollTo(viewModel.todayDayNumber, anchor: .center)
                            }
                        } label: {
                            Label("Today", systemImage: "scope")
                        }
                        .accessibilityHint("Scrolls to today's workout")
                    }
                }
                .task {
                    viewModel.load()
                    guard !hasScrolledToToday else { return }
                    hasScrolledToToday = true
                    try? await Task.sleep(for: .milliseconds(300))
                    withAnimation(Theme.Motion.spring) {
                        proxy.scrollTo(viewModel.todayDayNumber, anchor: .center)
                    }
                }
                .onChange(of: container.dataVersion) { _, _ in
                    viewModel.load()
                }
            }
        }
    }

    // MARK: Header

    private var header: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.m) {
            HStack(alignment: .center, spacing: Theme.Spacing.m) {
                ScoreGauge(
                    score: viewModel.completedDays,
                    maxScore: WorkoutProgramService.totalDays,
                    tint: Theme.accent,
                    lineWidth: 10,
                    label: "of 30"
                )
                .frame(width: 96, height: 96)

                VStack(alignment: .leading, spacing: 4) {
                    Text(viewModel.isProgramActive ? "Day \(viewModel.todayDayNumber) · Week \(viewModel.currentWeek)" : "Program schedule")
                        .font(.title2.bold())
                    Text(viewModel.weekSummary)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("\(viewModel.programStartDate.formatted(.dateTime.day().month(.abbreviated))) – \(viewModel.programEndDate.formatted(.dateTime.day().month(.abbreviated).year()))")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }

            ProgressBar(progress: viewModel.completion, tint: Theme.accent, height: 10)
                .accessibilityLabel("Program completion \(Int((viewModel.completion * 100).rounded())) percent")

            HStack(spacing: Theme.Spacing.s) {
                StatTile(title: "Completed", value: "\(viewModel.completedDays)", unit: "days", symbol: "checkmark.seal.fill", tint: Fit30Palette.success)
                StatTile(title: "Streak", value: "\(viewModel.streak)", unit: "days", symbol: "flame.fill", tint: Fit30Palette.danger)
                StatTile(title: "Week", value: "\(viewModel.currentWeek)", unit: "of 5", symbol: "calendar", tint: Fit30Palette.water)
            }

            if let today = viewModel.todayRow, viewModel.isProgramActive {
                NavigationLink(value: today.day.dayNumber) {
                    HStack(spacing: Theme.Spacing.s) {
                        Image(systemName: today.day.focus.symbol)
                            .font(.title2)
                            .foregroundStyle(.white)
                            .frame(width: 48, height: 48)
                            .background(Theme.color(for: today.day.focus).gradient, in: RoundedRectangle(cornerRadius: Theme.Radius.small, style: .continuous))
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Today's workout")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Theme.accent)
                            Text(today.day.focus.title)
                                .font(.headline)
                            Text("\(today.day.exercises.count) exercises · \(today.day.estimatedMinutes) min · \(today.day.estimatedCalories) kcal")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: today.isCompleted ? "checkmark.circle.fill" : "play.circle.fill")
                            .font(.title)
                            .foregroundStyle(today.isCompleted ? Fit30Palette.success : Theme.accent)
                    }
                    .glassCard(tint: Theme.accent)
                }
                .buttonStyle(.plain)
                .accessibilityHint("Opens today's workout")
            }
        }
        .padding(.top, Theme.Spacing.xs)
    }

    @ViewBuilder
    private var kneeCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            Toggle(isOn: Binding(
                get: { viewModel.kneePainMode },
                set: { viewModel.setKneePainMode($0) }
            )) {
                Label {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Knee Pain Mode")
                            .font(.headline)
                        Text(viewModel.kneePainMode
                             ? "Every knee-loading exercise is replaced with its alternative."
                             : "Turn on when your knee hurts — Fit30 swaps in knee-friendly alternatives.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                } icon: {
                    Image(systemName: "figure.walk.motion.trianglebadge.exclamationmark")
                        .foregroundStyle(Fit30Palette.warning)
                }
            }
            .tint(Theme.accent)

            if viewModel.hasKneeInjury {
                Text("No jumping · No burpees · Squats stop at bench height")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Fit30Palette.warning)
            }
        }
        .glassCard(tint: viewModel.kneePainMode ? Fit30Palette.warning : nil)
        .sensoryFeedback(.selection, trigger: viewModel.kneePainMode)
    }

    private func weekHeader(_ section: WorkoutProgramViewModel.WeekSection) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text("Week \(section.week)")
                    .font(.title3.bold())
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Text("\(section.completedCount)/\(section.rows.count) done")
                    .font(.caption.weight(.semibold).monospacedDigit())
                    .foregroundStyle(section.completedCount == section.rows.count ? Fit30Palette.success : .secondary)
            }
            Text(section.summary)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }
}

struct WorkoutDayRowView: View {
    let row: WorkoutProgramViewModel.DayRow

    private var tint: Color { Theme.color(for: row.day.focus) }

    var body: some View {
        HStack(spacing: Theme.Spacing.s) {
            ZStack {
                Circle()
                    .fill(tint.opacity(0.18))
                Image(systemName: row.day.focus.symbol)
                    .font(.title3)
                    .foregroundStyle(tint)
            }
            .frame(width: 48, height: 48)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text("Day \(row.day.dayNumber)")
                        .font(.caption.bold())
                        .foregroundStyle(tint)
                    Text(row.day.date.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated)))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    if row.isToday {
                        TagChip(text: "Today", tint: Theme.accent)
                    }
                }
                Text(row.day.focus.title)
                    .font(.headline)
                    .lineLimit(2)
                WorkoutChipFlow(spacing: 10) {
                    Label("\(row.day.estimatedMinutes) min", systemImage: "clock")
                    Label("\(row.day.estimatedCalories) kcal", systemImage: "flame")
                    Label(row.day.difficulty.displayName, systemImage: "speedometer")
                        .foregroundStyle(Theme.color(for: row.day.difficulty))
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)

            statusIndicator
        }
        .glassCard(padding: Theme.Spacing.s, cornerRadius: Theme.Radius.medium, tint: row.isToday ? Theme.accent : nil)
        .overlay {
            if row.isToday {
                RoundedRectangle(cornerRadius: Theme.Radius.medium, style: .continuous)
                    .strokeBorder(Theme.accent.opacity(0.8), lineWidth: 1.5)
            }
        }
        .opacity(row.isMissed ? 0.65 : 1)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityText)
        .accessibilityHint("Opens the workout details")
    }

    @ViewBuilder
    private var statusIndicator: some View {
        if row.isCompleted {
            Image(systemName: "checkmark.circle.fill")
                .font(.title2)
                .foregroundStyle(Fit30Palette.success)
        } else if row.completion > 0 {
            ProgressRing(progress: row.completion, color: Theme.accent, lineWidth: 4)
                .frame(width: 30, height: 30)
        } else {
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
    }

    private var accessibilityText: String {
        var parts = [
            "Day \(row.day.dayNumber)",
            row.day.date.formatted(date: .complete, time: .omitted),
            row.day.focus.title,
            "\(row.day.estimatedMinutes) minutes",
            "\(row.day.estimatedCalories) calories",
            row.day.difficulty.displayName
        ]
        if row.isToday { parts.append("Today") }
        if row.isCompleted {
            parts.append("Completed")
        } else if row.completion > 0 {
            parts.append("\(Int((row.completion * 100).rounded())) percent done")
        }
        return parts.joined(separator: ", ")
    }
}

#Preview("Workout Program") {
    WorkoutProgramScreen()
        .environment(AppContainer.preview())
        .preferredColorScheme(.dark)
}
