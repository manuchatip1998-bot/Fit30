//
//  WorkoutSessionView.swift
//  Fit30
//
//  Full-screen workout player: set tracker, rest timer, next/previous
//  exercise, feel feedback, knee-pain swaps and Finish Workout.
//

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct WorkoutSessionView: View {
    @Environment(AppContainer.self) private var container
    let dayNumber: Int

    init(dayNumber: Int) {
        self.dayNumber = dayNumber
    }

    var body: some View {
        WorkoutSessionContentView(viewModel: WorkoutSessionViewModel(container: container, dayNumber: dayNumber))
            .id(dayNumber)
    }
}

struct WorkoutSessionContentView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var viewModel: WorkoutSessionViewModel
    @State private var confirmFinish = false

    init(viewModel: WorkoutSessionViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            Group {
                if let summary = viewModel.summary {
                    WorkoutSessionSummaryView(summary: summary, dayNumber: viewModel.dayNumber, focus: viewModel.day?.focus) {
                        dismiss()
                    }
                    .transition(.scale.combined(with: .opacity))
                } else if let prescription = viewModel.currentPrescription {
                    sessionContent(prescription)
                } else {
                    ProgressView("Preparing workout…")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .fit30ScreenBackground()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.headline)
                    }
                    .accessibilityLabel("Close workout. Progress is saved.")
                }
                ToolbarItem(placement: .principal) {
                    if viewModel.summary == nil {
                        elapsedTimer
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    if viewModel.summary == nil {
                        Button("Finish") {
                            if viewModel.allExercisesDone {
                                withAnimation(Theme.Motion.bouncy) { viewModel.finish() }
                            } else {
                                confirmFinish = true
                            }
                        }
                        .font(.headline)
                        .foregroundStyle(Theme.accent)
                    }
                }
            }
        }
        .task { viewModel.load() }
        .task(id: viewModel.restEndDate) {
            guard let end = viewModel.restEndDate else { return }
            let remaining = end.timeIntervalSinceNow
            if remaining > 0 {
                try? await Task.sleep(for: .seconds(remaining))
            }
            guard !Task.isCancelled else { return }
            viewModel.restDidFinish(expectedEnd: end)
        }
        .sensoryFeedback(.impact(weight: .medium), trigger: viewModel.setCompletedCount)
        .sensoryFeedback(.success, trigger: viewModel.restFinishedCount)
        .sensoryFeedback(.selection, trigger: viewModel.exerciseChangedCount)
        .sheet(isPresented: $viewModel.isShowingFeelPicker) {
            WorkoutFeelPicker(exerciseName: viewModel.currentPrescription?.exercise.name ?? "Exercise") { feel in
                withAnimation(Theme.Motion.spring) { viewModel.recordFeel(feel) }
            } onSkip: {
                viewModel.skipFeel()
            }
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
            .interactiveDismissDisabled()
        }
        .alert(
            "Swap to a knee-friendly exercise?",
            isPresented: Binding(
                get: { viewModel.painAlternative != nil },
                set: { if !$0 { viewModel.dismissPainSwap() } }
            ),
            presenting: viewModel.painAlternative
        ) { alternative in
            Button("Swap to \(alternative.exercise.name)") {
                withAnimation(Theme.Motion.spring) { viewModel.confirmPainSwap() }
            }
            Button("Swap & Turn On Knee Pain Mode") {
                viewModel.enableKneePainMode()
                withAnimation(Theme.Motion.spring) { viewModel.confirmPainSwap() }
            }
            Button("Not Now", role: .cancel) {
                viewModel.dismissPainSwap()
            }
        } message: { alternative in
            Text("Stop if you feel sharp pain. \(alternative.exercise.name) (\(alternative.volumeText)) works similar muscles with \(alternative.exercise.kneeStress.displayName.lowercased()).")
        }
        .confirmationDialog("Finish workout early?", isPresented: $confirmFinish, titleVisibility: .visible) {
            Button("Finish Workout") {
                withAnimation(Theme.Motion.bouncy) { viewModel.finish() }
            }
            Button("Keep Going", role: .cancel) {}
        } message: {
            Text("\(viewModel.completedExercises) of \(viewModel.prescriptions.count) exercises are done. Calories are estimated from completed sets.")
        }
        .onAppear { setScreenAwake(true) }
        .onDisappear { setScreenAwake(false) }
    }

    // MARK: Content

    private func sessionContent(_ prescription: ExercisePrescription) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.m) {
                progressHeader

                ExerciseMediaPlaceholder(
                    symbol: prescription.exercise.symbol,
                    tint: Theme.color(for: viewModel.day?.focus ?? .push),
                    height: 180,
                    caption: prescription.exercise.name
                )

                exerciseHeader(prescription)

                if let end = viewModel.restEndDate {
                    WorkoutRestTimerView(
                        endDate: end,
                        totalSeconds: viewModel.restTotalSeconds,
                        nextSetText: viewModel.nextSetIndex.map { "Next: Set \($0 + 1) of \(prescription.sets)" },
                        onAdjust: { viewModel.adjustRest(by: $0) },
                        onSkip: { withAnimation(Theme.Motion.spring) { viewModel.skipRest() } }
                    )
                    .transition(.scale(scale: 0.9).combined(with: .opacity))
                }

                setTracker(prescription)

                exerciseNavigation

                if let alternative = viewModel.currentAlternative, viewModel.currentLog?.isCompleted == false {
                    Button {
                        viewModel.requestSwapCurrent()
                    } label: {
                        Label("Knee pain? Swap to \(alternative.exercise.name)", systemImage: "bandage.fill")
                            .multilineTextAlignment(.center)
                    }
                    .buttonStyle(SecondaryButtonStyle(tint: Fit30Palette.warning))
                }

                if let tip = prescription.exercise.tips.first {
                    Label(tip, systemImage: "lightbulb.fill")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .glassCard(padding: Theme.Spacing.s, cornerRadius: Theme.Radius.medium, tint: Fit30Palette.carbs)
                }

                finishButton
            }
            .padding(.horizontal, Theme.Spacing.m)
            .padding(.bottom, Theme.Spacing.xxl)
            .animation(Theme.Motion.spring, value: viewModel.restEndDate)
            .animation(Theme.Motion.spring, value: viewModel.currentIndex)
        }
    }

    private var progressHeader: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Exercise \(viewModel.currentIndex + 1) of \(viewModel.prescriptions.count)")
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Text("\(Int((viewModel.overallProgress * 100).rounded()))%")
                    .font(.subheadline.weight(.semibold).monospacedDigit())
                    .foregroundStyle(Theme.accent)
                    .contentTransition(.numericText())
            }
            ProgressBar(progress: viewModel.overallProgress, tint: Theme.accent, height: 8)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Exercise \(viewModel.currentIndex + 1) of \(viewModel.prescriptions.count), workout \(Int((viewModel.overallProgress * 100).rounded())) percent complete")
    }

    private var elapsedTimer: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            Label(context.date.timeIntervalSince(viewModel.sessionStart).clockText, systemImage: "stopwatch")
                .font(.headline.monospacedDigit())
                .foregroundStyle(.primary)
                .accessibilityLabel("Elapsed time \(context.date.timeIntervalSince(viewModel.sessionStart).hoursMinutesText)")
        }
    }

    private func exerciseHeader(_ prescription: ExercisePrescription) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(prescription.exercise.name)
                    .font(.title2.bold())
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if viewModel.currentLog?.isCompleted == true {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.title2)
                        .foregroundStyle(Fit30Palette.success)
                        .accessibilityLabel("Exercise complete")
                }
            }
            Text(prescription.exercise.muscleSummary)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            WorkoutChipFlow(spacing: 6) {
                TagChip(text: prescription.volumeText + (prescription.exercise.isUnilateral ? " /side" : ""), symbol: "repeat")
                if prescription.restSeconds > 0 {
                    TagChip(text: prescription.restText, symbol: "timer", tint: Fit30Palette.water)
                }
                TagChip(text: prescription.weightText, symbol: "dumbbell.fill", tint: Fit30Palette.fat)
                if prescription.isSubstitute {
                    TagChip(text: "Alternative", symbol: "arrow.triangle.swap", tint: Fit30Palette.warning)
                }
            }
        }
    }

    // MARK: Set tracker

    private func setTracker(_ prescription: ExercisePrescription) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            Text("Sets")
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            ForEach(Array(viewModel.currentSets.enumerated()), id: \.offset) { index, set in
                WorkoutSetRow(
                    index: index,
                    set: set,
                    prescription: prescription,
                    isNext: viewModel.nextSetIndex == index,
                    weightStep: viewModel.weightStep,
                    isAccessibilitySize: dynamicTypeSize.isAccessibilitySize,
                    onReps: { viewModel.adjustReps(setIndex: index, by: $0) },
                    onWeight: { viewModel.adjustWeight(setIndex: index, by: $0) },
                    onSeconds: { viewModel.adjustSeconds(setIndex: index, by: $0) },
                    onApplyWeight: { viewModel.applyWeightToRemainingSets(from: index) },
                    onToggle: {
                        withAnimation(Theme.Motion.spring) { viewModel.toggleSet(index) }
                    }
                )
            }
        }
        .glassCard()
    }

    private var exerciseNavigation: some View {
        HStack(spacing: Theme.Spacing.s) {
            Button {
                viewModel.goToPrevious()
            } label: {
                Label("Previous", systemImage: "chevron.left")
            }
            .buttonStyle(.fit30Secondary)
            .disabled(!viewModel.hasPrevious)

            Button {
                viewModel.goToNext()
            } label: {
                Label("Next Exercise", systemImage: "chevron.right")
                    .labelStyle(WorkoutTrailingIconLabelStyle())
            }
            .buttonStyle(.fit30Secondary)
            .disabled(!viewModel.hasNext)
        }
        .overlay(alignment: .bottom) {
            if let next = viewModel.nextPrescription {
                Text("Up next: \(next.exercise.name)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .offset(y: 22)
                    .accessibilityHidden(true)
            }
        }
        .padding(.bottom, viewModel.nextPrescription == nil ? 0 : Theme.Spacing.m)
    }

    private var finishButton: some View {
        Button {
            if viewModel.allExercisesDone {
                withAnimation(Theme.Motion.bouncy) { viewModel.finish() }
            } else {
                confirmFinish = true
            }
        } label: {
            Label("Finish Workout", systemImage: "flag.checkered")
        }
        .buttonStyle(PrimaryButtonStyle(tint: viewModel.allExercisesDone ? Fit30Palette.success : Theme.accent))
        .padding(.top, Theme.Spacing.s)
    }

    private func setScreenAwake(_ awake: Bool) {
        #if canImport(UIKit) && !os(watchOS)
        UIApplication.shared.isIdleTimerDisabled = awake
        #endif
    }
}

// MARK: - Rest timer

struct WorkoutRestTimerView: View {
    let endDate: Date
    let totalSeconds: Int
    var nextSetText: String?
    let onAdjust: (Int) -> Void
    let onSkip: () -> Void

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.25)) { context in
            let remaining = max(endDate.timeIntervalSince(context.date), 0)
            let progress = totalSeconds > 0 ? remaining / Double(totalSeconds) : 0
            HStack(spacing: Theme.Spacing.m) {
                ZStack {
                    Circle()
                        .stroke(Fit30Palette.water.opacity(0.18), lineWidth: 10)
                    Circle()
                        .trim(from: 0, to: max(min(progress, 1), 0.001))
                        .stroke(Fit30Palette.water, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .animation(.linear(duration: 0.25), value: progress)
                    VStack(spacing: 0) {
                        Text(remaining.clockText)
                            .font(.title2.bold().monospacedDigit())
                            .contentTransition(.numericText(countsDown: true))
                        Text("rest")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(width: 110, height: 110)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Rest timer, \(Int(remaining.rounded(.up))) seconds remaining")

                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text("Rest")
                        .font(.headline)
                    if let nextSetText {
                        Text(nextSetText)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    HStack(spacing: Theme.Spacing.xs) {
                        Button("−15s") { onAdjust(-15) }
                            .buttonStyle(PillButtonStyle(tint: Fit30Palette.water))
                            .accessibilityLabel("Subtract 15 seconds")
                        Button("+15s") { onAdjust(15) }
                            .buttonStyle(PillButtonStyle(tint: Fit30Palette.water))
                            .accessibilityLabel("Add 15 seconds")
                    }
                    Button("Skip Rest", action: onSkip)
                        .buttonStyle(PillButtonStyle(tint: Theme.accent, isSelected: true))
                }
                Spacer(minLength: 0)
            }
        }
        .glassCard(tint: Fit30Palette.water)
    }
}

// MARK: - Set row

struct WorkoutSetRow: View {
    let index: Int
    let set: SetEntry
    let prescription: ExercisePrescription
    let isNext: Bool
    let weightStep: Double
    let isAccessibilitySize: Bool
    let onReps: (Int) -> Void
    let onWeight: (Double) -> Void
    let onSeconds: (Int) -> Void
    let onApplyWeight: () -> Void
    let onToggle: () -> Void

    private var usesWeight: Bool { prescription.recommendedWeight != nil }
    private var isTimed: Bool { prescription.reps == nil }

    var body: some View {
        let layout = isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xs))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.s))

        layout {
            Text("Set \(index + 1)")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(isNext ? Theme.accent : .primary)
                .frame(minWidth: 52, alignment: .leading)

            if isTimed {
                stepper(
                    value: prescription.minutes != nil ? "\(set.seconds / 60) min" : "\(set.seconds) s",
                    label: prescription.minutes != nil ? "minutes" : "seconds",
                    decrement: { onSeconds(prescription.minutes != nil ? -60 : -5) },
                    increment: { onSeconds(prescription.minutes != nil ? 60 : 5) }
                )
            } else {
                stepper(
                    value: "\(set.reps)",
                    label: "reps",
                    decrement: { onReps(-1) },
                    increment: { onReps(1) }
                )
            }

            if usesWeight {
                stepper(
                    value: "\(WeightRange.format(set.weightKg)) kg",
                    label: "weight",
                    decrement: { onWeight(-weightStep) },
                    increment: { onWeight(weightStep) }
                )
                .contextMenu {
                    Button("Use this weight for remaining sets", systemImage: "arrow.down.to.line", action: onApplyWeight)
                }
            }

            if !isAccessibilitySize { Spacer(minLength: 0) }

            Button(action: onToggle) {
                Image(systemName: set.isDone ? "checkmark.circle.fill" : "circle")
                    .font(.title)
                    .foregroundStyle(set.isDone ? Fit30Palette.success : (isNext ? Theme.accent : Color.secondary))
                    .contentTransition(.symbolEffect(.replace))
                    .frame(minWidth: 44, minHeight: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(set.isDone ? "Set \(index + 1) done. Tap to undo." : "Complete set \(index + 1)")
        }
        .padding(.vertical, 4)
        .padding(.horizontal, Theme.Spacing.xs)
        .background {
            RoundedRectangle(cornerRadius: Theme.Radius.small, style: .continuous)
                .fill(set.isDone ? Fit30Palette.success.opacity(0.12) : (isNext ? Theme.accent.opacity(0.10) : .clear))
        }
        .opacity(set.isDone ? 0.85 : 1)
    }

    private func stepper(value: String, label: String, decrement: @escaping () -> Void, increment: @escaping () -> Void) -> some View {
        HStack(spacing: 4) {
            Button(action: decrement) {
                Image(systemName: "minus.circle.fill")
                    .font(.title3)
                    .foregroundStyle(.secondary)
                    .frame(minWidth: 32, minHeight: 36)
            }
            .buttonStyle(.plain)
            .disabled(set.isDone)
            .accessibilityLabel("Decrease \(label)")

            Text(value)
                .font(.subheadline.weight(.semibold).monospacedDigit())
                .frame(minWidth: 48)
                .contentTransition(.numericText())
                .accessibilityLabel("\(value) \(label == "weight" ? "" : label)")

            Button(action: increment) {
                Image(systemName: "plus.circle.fill")
                    .font(.title3)
                    .foregroundStyle(Theme.accent)
                    .frame(minWidth: 32, minHeight: 36)
            }
            .buttonStyle(.plain)
            .disabled(set.isDone)
            .accessibilityLabel("Increase \(label)")
        }
        .accessibilityElement(children: .contain)
    }
}

// MARK: - Feel picker

struct WorkoutFeelPicker: View {
    let exerciseName: String
    let onSelect: (ExerciseFeel) -> Void
    let onSkip: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.m) {
                    Text("How did \(exerciseName) feel?")
                        .font(.title3.bold())
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Your answer drives the next dumbbell recommendation.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: Theme.Spacing.s) {
                        ForEach(ExerciseFeel.allCases) { feel in
                            Button {
                                onSelect(feel)
                            } label: {
                                VStack(spacing: Theme.Spacing.xs) {
                                    Image(systemName: feel.symbol)
                                        .font(.largeTitle)
                                        .foregroundStyle(feel.tint)
                                    Text(feel.displayName)
                                        .font(.headline)
                                    Text(feel.guidance)
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                        .multilineTextAlignment(.center)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                .frame(maxWidth: .infinity, minHeight: 140)
                                .glassCard(padding: Theme.Spacing.s, cornerRadius: Theme.Radius.medium, tint: feel.tint)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(feel.displayName)
                            .accessibilityHint(feel.guidance)
                        }
                    }
                }
                .padding()
            }
            .fit30ScreenBackground()
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Skip", action: onSkip)
                }
            }
        }
    }
}

// MARK: - Summary

struct WorkoutSessionSummaryView: View {
    let summary: WorkoutSessionViewModel.Summary
    let dayNumber: Int
    let focus: WorkoutFocus?
    let onDone: () -> Void

    @State private var appeared = false

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.l) {
                Image(systemName: "trophy.fill")
                    .font(.system(size: 72))
                    .foregroundStyle(Fit30Palette.workoutGradient)
                    .symbolEffect(.bounce, value: appeared)
                    .padding(.top, Theme.Spacing.xl)
                    .accessibilityHidden(true)

                VStack(spacing: 4) {
                    Text("Workout Complete!")
                        .font(.largeTitle.bold())
                    Text("Day \(dayNumber)\(focus.map { " · \($0.title)" } ?? "")")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }
                .multilineTextAlignment(.center)

                LazyVGrid(columns: [GridItem(.flexible(), spacing: Theme.Spacing.s), GridItem(.flexible(), spacing: Theme.Spacing.s)], spacing: Theme.Spacing.s) {
                    StatTile(title: "Duration", value: summary.duration.clockText, symbol: "stopwatch.fill", tint: Fit30Palette.water)
                    StatTile(title: "Calories", value: "\(summary.calories)", unit: "kcal", symbol: "flame.fill", tint: Fit30Palette.danger)
                    StatTile(title: "Exercises", value: "\(summary.exercisesDone)/\(summary.exercisesTotal)", symbol: "checkmark.seal.fill", tint: Fit30Palette.success)
                    StatTile(title: "Sets", value: "\(summary.setsDone)", symbol: "square.stack.3d.up.fill", tint: Theme.accent)
                }

                if summary.volumeKg > 0 {
                    StatTile(
                        title: "Total Volume",
                        value: Int(summary.volumeKg.rounded()).formatted(),
                        unit: "kg",
                        symbol: "dumbbell.fill",
                        tint: Fit30Palette.fat,
                        caption: "Reps × dumbbell weight across completed sets"
                    )
                }

                Text("+\(XPRules.workoutCompleted) XP · Drink 500 ml water and eat your next meal within 2 hours.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                Button("Done", action: onDone)
                    .buttonStyle(.fit30Primary)
            }
            .padding()
        }
        .onAppear { appeared = true }
    }
}

/// Puts the icon after the title ("Next Exercise ›").
struct WorkoutTrailingIconLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 6) {
            configuration.title
            configuration.icon
        }
    }
}

#Preview("Workout Session") {
    WorkoutSessionView(dayNumber: 1)
        .environment(AppContainer.preview())
        .preferredColorScheme(.dark)
}
