//
//  WorkoutDayScreen.swift
//  Fit30
//
//  One program day: overview, warm-up, exercise checklist, cool-down and
//  the entry point to the live workout session.
//

import SwiftUI

struct WorkoutDayScreen: View {
    @Environment(AppContainer.self) private var container
    let dayNumber: Int

    init(dayNumber: Int) {
        self.dayNumber = dayNumber
    }

    var body: some View {
        WorkoutDayView(viewModel: WorkoutDayViewModel(container: container, dayNumber: dayNumber))
            .id(dayNumber)
    }
}

struct WorkoutDayView: View {
    @Environment(AppContainer.self) private var container
    @State private var viewModel: WorkoutDayViewModel
    @State private var showSession = false
    @State private var confirmReset = false

    init(viewModel: WorkoutDayViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.m) {
                if let day = viewModel.day {
                    hero(day)

                    if viewModel.hasKneeInjury {
                        SafetyBanner(
                            kind: .knee,
                            title: viewModel.kneePainMode ? "Knee Pain Mode is on" : "Knee-friendly session",
                            message: viewModel.kneePainMode
                                ? "Exercises that load the knee have been swapped for alternatives."
                                : "No jumping, no burpees and squats stop at bench height. Stop any exercise that causes sharp pain."
                        )
                    }

                    WorkoutListCard(title: "Warm-Up · ~5 min", symbol: "flame", items: day.warmUp, tint: Fit30Palette.warning)

                    SectionHeader(
                        title: "Exercises",
                        subtitle: "\(viewModel.completedCount) of \(viewModel.items.count) done · tap a row for details"
                    )

                    ForEach(Array(viewModel.items.enumerated()), id: \.element.id) { index, item in
                        WorkoutExerciseRow(item: item, index: index) {
                            withAnimation(Theme.Motion.spring) { viewModel.toggle(item) }
                        }
                    }

                    WorkoutListCard(title: "Cool-Down", symbol: "wind", items: day.coolDown, tint: Fit30Palette.water)

                    actions
                } else {
                    ProgressView()
                        .frame(maxWidth: .infinity, minHeight: 200)
                }
            }
            .padding(.horizontal, Theme.Spacing.m)
            .padding(.bottom, Theme.Spacing.xxl)
        }
        .fit30ScreenBackground()
        .navigationTitle("Day \(viewModel.dayNumber)")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showSession = true
                } label: {
                    Label("Start", systemImage: "play.fill")
                }
                .accessibilityLabel(viewModel.startButtonTitle)
            }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: viewModel.toggleCount)
        .task { viewModel.load() }
        .onChange(of: container.dataVersion) { _, _ in viewModel.load() }
        .fullScreenCover(isPresented: $showSession, onDismiss: { viewModel.load() }) {
            WorkoutSessionView(dayNumber: viewModel.dayNumber)
                .environment(container)
        }
        .confirmationDialog("Reset this workout?", isPresented: $confirmReset, titleVisibility: .visible) {
            Button("Reset Progress", role: .destructive) {
                withAnimation(Theme.Motion.spring) { viewModel.reset() }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("All sets for Day \(viewModel.dayNumber) will be marked as not done.")
        }
    }

    // MARK: Hero

    private func hero(_ day: WorkoutDay) -> some View {
        let tint = Theme.color(for: day.focus)
        return VStack(alignment: .leading, spacing: Theme.Spacing.m) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Day \(day.dayNumber) · Week \(day.weekNumber)")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.85))
                    Text(day.focus.title)
                        .font(.largeTitle.bold())
                        .foregroundStyle(.white)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(day.focus.subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.8))
                    Text(day.date.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                }
                Spacer(minLength: 0)
                Image(systemName: day.focus.symbol)
                    .font(.system(.largeTitle))
                    .foregroundStyle(.white)
                    .symbolEffect(.pulse, options: .repeating, isActive: !viewModel.isCompleted)
                    .accessibilityHidden(true)
            }

            WorkoutChipFlow(spacing: 8) {
                heroChip("\(day.estimatedMinutes) min", symbol: "clock.fill")
                heroChip("\(day.estimatedCalories) kcal", symbol: "flame.fill")
                heroChip(day.difficulty.displayName, symbol: "speedometer")
                heroChip("\(day.totalSets) sets", symbol: "square.stack.3d.up.fill")
            }

            Label(day.weekProgressionSummary, systemImage: "chart.line.uptrend.xyaxis")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)

            if viewModel.isCompleted {
                Label(
                    "Completed · \(TimeInterval(viewModel.durationSeconds).hoursMinutesText) · \(viewModel.caloriesBurned) kcal",
                    systemImage: "checkmark.seal.fill"
                )
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
            } else if viewModel.progress > 0 {
                VStack(alignment: .leading, spacing: 6) {
                    Text("\(Int((viewModel.progress * 100).rounded()))% done")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.white)
                    ProgressBar(progress: viewModel.progress, tint: .white, height: 6)
                }
            }
        }
        .padding(Theme.Spacing.l)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                .fill(LinearGradient(colors: [tint, tint.opacity(0.55), Fit30Palette.surface], startPoint: .topLeading, endPoint: .bottomTrailing))
        }
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                .strokeBorder(.white.opacity(0.15), lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
    }

    private func heroChip(_ text: String, symbol: String) -> some View {
        Label(text, systemImage: symbol)
            .font(.caption.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(.white.opacity(0.18), in: Capsule())
    }

    // MARK: Actions

    private var actions: some View {
        VStack(spacing: Theme.Spacing.s) {
            Button {
                showSession = true
            } label: {
                Label(viewModel.startButtonTitle, systemImage: viewModel.isStarted ? "play.circle.fill" : "play.fill")
            }
            .buttonStyle(.fit30Primary)

            if viewModel.isCompleted {
                Button {
                    confirmReset = true
                } label: {
                    Label("Reset Day", systemImage: "arrow.counterclockwise")
                }
                .buttonStyle(SecondaryButtonStyle(tint: Fit30Palette.danger))
            } else {
                Button {
                    withAnimation(Theme.Motion.spring) { viewModel.completeDay() }
                } label: {
                    Label("Mark Day Complete", systemImage: "checkmark.circle")
                }
                .buttonStyle(.fit30Secondary)
                .disabled(viewModel.isFuture)

                if viewModel.isFuture {
                    Text("You can preview future days, but they can only be completed on or after their date.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
        }
        .padding(.top, Theme.Spacing.s)
    }
}

/// Exercise row: checkbox + summary, tapping opens the exercise details.
struct WorkoutExerciseRow: View {
    let item: WorkoutDayViewModel.Item
    let index: Int
    let onToggle: () -> Void

    private var prescription: ExercisePrescription { item.prescription }
    private var exercise: Exercise { prescription.exercise }

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.s) {
            Button(action: onToggle) {
                Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(item.isCompleted ? Fit30Palette.success : Color.secondary)
                    .contentTransition(.symbolEffect(.replace))
                    .frame(minWidth: 44, minHeight: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(item.isCompleted ? "Mark \(exercise.name) as not done" : "Mark \(exercise.name) as done")

            NavigationLink {
                ExerciseDetailScreen(prescription: prescription)
            } label: {
                HStack(alignment: .center, spacing: Theme.Spacing.s) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Text("\(index + 1).")
                                .font(.subheadline.bold().monospacedDigit())
                                .foregroundStyle(Theme.accent)
                            Text(exercise.name)
                                .font(.headline)
                                .strikethrough(item.isCompleted, color: .secondary)
                                .foregroundStyle(item.isCompleted ? .secondary : .primary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Text(exercise.muscleSummary)
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        WorkoutChipFlow(spacing: 6) {
                            TagChip(text: prescription.volumeText + (exercise.isUnilateral ? " /side" : ""), symbol: "repeat")
                            if prescription.restSeconds > 0 {
                                TagChip(text: prescription.restText, symbol: "timer", tint: Fit30Palette.water)
                            }
                            if prescription.recommendedWeight != nil {
                                TagChip(text: prescription.weightText, symbol: "dumbbell.fill", tint: Fit30Palette.fat)
                            }
                            if exercise.kneeStress >= .low {
                                TagChip(text: exercise.kneeStress.displayName, symbol: "figure.walk", tint: exercise.kneeStress.tint)
                            }
                            if prescription.isSubstitute {
                                TagChip(text: "Alternative", symbol: "arrow.triangle.swap", tint: Fit30Palette.warning)
                            }
                            if let feel = item.feel {
                                TagChip(text: feel.displayName, symbol: feel.symbol, tint: feel.tint)
                            }
                        }

                        if !item.isCompleted, item.completedSets > 0 {
                            Text("\(item.completedSets)/\(prescription.sets) sets done")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Theme.accent)
                        }
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.tertiary)
                        .accessibilityHidden(true)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityHint("Shows instructions, tips and the knee-friendly alternative")
        }
        .glassCard(padding: Theme.Spacing.s, cornerRadius: Theme.Radius.medium, tint: item.isCompleted ? Fit30Palette.success : nil)
    }
}

#Preview("Workout Day") {
    NavigationStack {
        WorkoutDayScreen(dayNumber: 1)
    }
    .environment(AppContainer.preview())
    .preferredColorScheme(.dark)
}
