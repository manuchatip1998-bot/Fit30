//
//  CalendarScreen.swift
//  Fit30
//
//  Month calendar showing workout, meal, water, sleep and weight completion.
//

import SwiftUI

struct CalendarScreen: View {
    @Environment(AppContainer.self) private var container

    var body: some View {
        CalendarMonthView(viewModel: CalendarViewModel(container: container))
    }
}

struct CalendarMonthView: View {
    @Environment(AppContainer.self) private var container
    @State private var viewModel: CalendarViewModel

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)

    init(viewModel: CalendarViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.l) {
                monthCard
                legend
                if let summary = viewModel.selectedSummary {
                    CalendarDayDetailCard(summary: summary)
                        .id(summary.date)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                }
                monthStatsCard
            }
            .padding(.horizontal, Theme.Spacing.m)
            .padding(.bottom, Theme.Spacing.xxl)
            .animation(Theme.Motion.spring, value: viewModel.selectedDate)
        }
        .fit30ScreenBackground()
        .navigationTitle("Calendar")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Today") { viewModel.showToday() }
                    .disabled(viewModel.isShowingCurrentMonth && viewModel.selectedSummary?.isToday == true)
            }
        }
        .sensoryFeedback(.selection, trigger: viewModel.selectedDate)
        .task { viewModel.load() }
        .onChange(of: container.dataVersion) { viewModel.load() }
    }

    // MARK: Month grid

    private var monthCard: some View {
        VStack(spacing: Theme.Spacing.s) {
            HStack {
                Button {
                    viewModel.showPreviousMonth()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.headline)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("Previous month")

                Spacer()
                Text(viewModel.monthTitle)
                    .font(.title3.bold())
                    .contentTransition(.opacity)
                    .accessibilityAddTraits(.isHeader)
                Spacer()

                Button {
                    viewModel.showNextMonth()
                } label: {
                    Image(systemName: "chevron.right")
                        .font(.headline)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("Next month")
            }
            .foregroundStyle(Theme.accent)

            HStack(spacing: 6) {
                ForEach(Array(viewModel.weekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                    Text(symbol)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }
            .accessibilityHidden(true)

            LazyVGrid(columns: columns, spacing: 6) {
                ForEach(0..<viewModel.leadingBlanks, id: \.self) { _ in
                    Color.clear
                        .frame(minHeight: 54)
                        .accessibilityHidden(true)
                }
                ForEach(viewModel.days) { day in
                    Button {
                        viewModel.select(day)
                    } label: {
                        CalendarDayCell(
                            summary: day,
                            isSelected: Calendar.current.isDate(day.date, inSameDayAs: viewModel.selectedDate)
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(day.accessibilityText)
                    .accessibilityAddTraits(Calendar.current.isDate(day.date, inSameDayAs: viewModel.selectedDate) ? .isSelected : [])
                }
            }
        }
        .glassCard(padding: Theme.Spacing.s)
        .gesture(
            DragGesture(minimumDistance: 30)
                .onEnded { value in
                    if value.translation.width < -60 { viewModel.showNextMonth() }
                    if value.translation.width > 60 { viewModel.showPreviousMonth() }
                }
        )
    }

    private var legend: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: Theme.Spacing.xs)], alignment: .leading, spacing: Theme.Spacing.xs) {
            CalendarLegendItem(color: CalendarIndicator.workout, title: "Workout")
            CalendarLegendItem(color: CalendarIndicator.meals, title: "All meals")
            CalendarLegendItem(color: CalendarIndicator.water, title: "Water goal")
            CalendarLegendItem(color: CalendarIndicator.sleep, title: "Sleep goal")
            CalendarLegendItem(color: CalendarIndicator.weight, title: "Weight log")
            HStack(spacing: 6) {
                RoundedRectangle(cornerRadius: 3)
                    .strokeBorder(Theme.accent, lineWidth: 1.5)
                    .frame(width: 12, height: 12)
                Text("Today")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .glassCard(padding: Theme.Spacing.s, cornerRadius: Theme.Radius.medium)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Legend: orange workout, green all meals, blue water goal, purple sleep goal, white weight logged")
    }

    private var monthStatsCard: some View {
        let stats = viewModel.monthStats
        return VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            SectionHeader(title: "This Month", subtitle: viewModel.monthTitle)
            LazyVGrid(columns: [GridItem(.flexible(), spacing: Theme.Spacing.s), GridItem(.flexible(), spacing: Theme.Spacing.s)], spacing: Theme.Spacing.s) {
                StatTile(title: "Workouts", value: "\(stats.workouts)", symbol: "dumbbell.fill", tint: CalendarIndicator.workout)
                StatTile(title: "Full meal days", value: "\(stats.fullMealDays)", symbol: "fork.knife", tint: CalendarIndicator.meals)
                StatTile(title: "Water goal days", value: "\(stats.waterDays)", symbol: "drop.fill", tint: CalendarIndicator.water)
                StatTile(title: "Sleep goal nights", value: "\(stats.sleepDays)", symbol: "moon.zzz.fill", tint: CalendarIndicator.sleep)
            }
        }
    }
}

enum CalendarIndicator {
    static let workout = Fit30Palette.orange
    static let meals = Fit30Palette.calories
    static let water = Fit30Palette.water
    static let sleep = Fit30Palette.sleep
    static let weight = Color.white
}

struct CalendarDayCell: View {
    let summary: CalendarDaySummary
    let isSelected: Bool

    private var focusTint: Color {
        summary.focus.map { Theme.color(for: $0) } ?? Color.white
    }

    var body: some View {
        VStack(spacing: 5) {
            Text("\(summary.dayOfMonth)")
                .font(.callout.weight(summary.isToday ? .bold : .medium).monospacedDigit())
                .foregroundStyle(summary.isToday ? Theme.accent : .primary)
            if summary.isFuture {
                Circle()
                    .fill(Color.clear)
                    .frame(width: 5, height: 5)
            } else {
                HStack(spacing: 2) {
                    dot(CalendarIndicator.workout, opacity: summary.workoutCompleted ? 1 : (summary.hasWorkoutProgress ? 0.45 : 0))
                    dot(CalendarIndicator.meals, opacity: summary.mealRatio >= 1 ? 1 : (summary.mealsEaten > 0 ? 0.45 : 0))
                    dot(CalendarIndicator.water, opacity: summary.waterGoalMet ? 1 : (summary.waterMl > 0 ? 0.35 : 0))
                    dot(CalendarIndicator.sleep, opacity: summary.sleepGoalMet ? 1 : (summary.sleepHours != nil ? 0.35 : 0))
                    dot(CalendarIndicator.weight, opacity: summary.weightKg != nil ? 1 : 0)
                }
            }
        }
        .frame(maxWidth: .infinity, minHeight: 54)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(summary.dayNumber == nil ? Color.white.opacity(isSelected ? 0.14 : 0.03) : focusTint.opacity(isSelected ? 0.42 : 0.15))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(summary.isToday ? Theme.accent : (isSelected ? Color.white.opacity(0.5) : .clear), lineWidth: summary.isToday ? 2 : 1)
        )
        .opacity(summary.isFuture ? 0.6 : 1)
        .contentShape(Rectangle())
    }

    private func dot(_ color: Color, opacity: Double) -> some View {
        Circle()
            .fill(opacity > 0 ? color.opacity(opacity) : Color.white.opacity(0.12))
            .frame(width: 5, height: 5)
    }
}

struct CalendarLegendItem: View {
    let color: Color
    let title: String

    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

struct CalendarDayDetailCard: View {
    let summary: CalendarDaySummary

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(summary.date.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                        .font(.headline)
                    if let dayNumber = summary.dayNumber, let focus = summary.focus {
                        Text("Day \(dayNumber) · \(focus.title)")
                            .font(.subheadline)
                            .foregroundStyle(Theme.color(for: focus))
                    } else {
                        Text("Outside the 30-day program")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
                if summary.isToday {
                    TagChip(text: "Today", symbol: "sun.max.fill")
                }
            }

            Divider()

            detailRow(
                symbol: "dumbbell.fill",
                tint: CalendarIndicator.workout,
                title: "Workout",
                value: summary.workoutStatusText,
                done: summary.workoutCompleted
            )
            detailRow(
                symbol: "fork.knife",
                tint: CalendarIndicator.meals,
                title: "Meals",
                value: summary.isFuture ? "—" : "\(summary.mealsEaten) of \(summary.mealsPlanned) eaten",
                done: summary.mealsEaten >= summary.mealsPlanned
            )
            detailRow(
                symbol: "drop.fill",
                tint: CalendarIndicator.water,
                title: "Water",
                value: summary.isFuture ? "—" : "\(Double(summary.waterMl).litersText) of \(Double(summary.waterGoalMl).litersText)",
                done: summary.waterGoalMet
            )
            detailRow(
                symbol: "moon.zzz.fill",
                tint: CalendarIndicator.sleep,
                title: "Sleep",
                value: summary.sleepHours.map { "\($0.formatted(decimals: 1)) h of \(summary.sleepGoalHours.formatted(decimals: 2)) h" } ?? "Not logged",
                done: summary.sleepHours != nil && summary.sleepGoalMet
            )
            detailRow(
                symbol: "scalemass.fill",
                tint: CalendarIndicator.weight,
                title: "Weight",
                value: summary.weightKg.map { "\($0.formatted(decimals: 1)) kg" } ?? "Not logged",
                done: summary.weightKg != nil
            )

            if let dayNumber = summary.dayNumber {
                NavigationLink {
                    WorkoutDayScreen(dayNumber: dayNumber)
                } label: {
                    Label("Open Day \(dayNumber) Workout", systemImage: "arrow.right.circle.fill")
                }
                .buttonStyle(SecondaryButtonStyle())
                .padding(.top, Theme.Spacing.xxs)
            }
        }
        .glassCard(tint: summary.focus.map { Theme.color(for: $0) })
    }

    private func detailRow(symbol: String, tint: Color, title: String, value: String, done: Bool) -> some View {
        HStack(spacing: Theme.Spacing.s) {
            Image(systemName: symbol)
                .foregroundStyle(tint)
                .frame(width: 24)
            Text(title)
                .font(.subheadline)
            Spacer()
            Text(value)
                .font(.subheadline.monospacedDigit())
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.trailing)
            Image(systemName: done ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(done ? Fit30Palette.success : Color.secondary.opacity(0.5))
                .accessibilityHidden(true)
        }
        .accessibilityElement(children: .combine)
        .accessibilityValue(done ? "Goal met" : "")
    }
}

#Preview("Calendar") {
    NavigationStack {
        CalendarScreen()
    }
    .environment(AppContainer.preview())
    .preferredColorScheme(.dark)
}
