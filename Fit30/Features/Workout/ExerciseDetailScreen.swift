//
//  ExerciseDetailScreen.swift
//  Fit30
//
//  Everything about one exercise: animation placeholder, prescription,
//  progressive overload, personal weight advice, instructions, tips,
//  common mistakes, safety notes and the knee-friendly alternative.
//

import SwiftUI
import Observation

@MainActor
@Observable
final class ExerciseDetailViewModel {
    let prescription: ExercisePrescription
    @ObservationIgnored private let container: AppContainer

    private(set) var advice: WeightAdvice?
    private(set) var lastPerformance: ExercisePerformance?
    private(set) var safetyNotes: [String] = []
    private(set) var alternative: ExercisePrescription?
    private(set) var originalExercise: Exercise?
    private(set) var hasKneeInjury = false

    init(container: AppContainer, prescription: ExercisePrescription) {
        self.container = container
        self.prescription = prescription
    }

    var exercise: Exercise { prescription.exercise }

    var weekSummary: String { ProgressiveOverloadEngine.weekSummary(for: prescription.overload.week) }

    func load() {
        let profile = container.profile
        hasKneeInjury = profile.hasKneeInjury

        let history = container.workoutRepository.performanceHistory(limit: 200)
        advice = ProgressiveOverloadEngine.advice(for: exercise, history: history)
        lastPerformance = history
            .filter { $0.exerciseID == exercise.id }
            .max { $0.date < $1.date }

        safetyNotes = container.injurySafety.safetyNotes(for: exercise, conditions: profile.medicalConditions)
        originalExercise = prescription.originalExerciseID.flatMap(ExerciseLibrary.exercise(id:))

        if let alternativeExercise = container.injurySafety.alternative(for: exercise) {
            alternative = container.programService.swap(
                prescription,
                with: alternativeExercise,
                startDate: profile.programStartDate,
                options: container.programOptions
            )
        } else {
            alternative = nil
        }
    }
}

struct ExerciseDetailScreen: View {
    @Environment(AppContainer.self) private var container
    let prescription: ExercisePrescription

    init(prescription: ExercisePrescription) {
        self.prescription = prescription
    }

    var body: some View {
        ExerciseDetailView(viewModel: ExerciseDetailViewModel(container: container, prescription: prescription))
            .id(prescription.id)
    }
}

struct ExerciseDetailView: View {
    @Environment(AppContainer.self) private var container
    @State private var viewModel: ExerciseDetailViewModel

    init(viewModel: ExerciseDetailViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    private var exercise: Exercise { viewModel.exercise }
    private var prescription: ExercisePrescription { viewModel.prescription }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.m) {
                ExerciseMediaPlaceholder(
                    symbol: exercise.symbol,
                    tint: Theme.accent,
                    height: 220,
                    caption: "Exercise animation"
                )

                titleBlock

                if let original = viewModel.originalExercise {
                    SafetyBanner(
                        kind: .info,
                        title: "Replaces \(original.name)",
                        message: "Fit30 swapped this in because of Knee Pain Mode or your available equipment."
                    )
                }

                prescriptionGrid
                overloadCard
                adviceCard

                WorkoutListCard(title: "How to Do It", symbol: "list.number", items: exercise.instructions, tint: Theme.accent, numbered: true)

                if !exercise.tips.isEmpty {
                    WorkoutListCard(title: "Tips", symbol: "lightbulb.fill", items: exercise.tips, tint: Fit30Palette.carbs)
                }

                if !exercise.commonMistakes.isEmpty {
                    WorkoutListCard(title: "Common Mistakes", symbol: "xmark.octagon.fill", items: exercise.commonMistakes, tint: Fit30Palette.danger)
                }

                if !viewModel.safetyNotes.isEmpty {
                    WorkoutListCard(title: "Safety", symbol: "cross.case.fill", items: viewModel.safetyNotes, tint: Fit30Palette.warning)
                }

                alternativeCard
            }
            .padding(.horizontal, Theme.Spacing.m)
            .padding(.bottom, Theme.Spacing.xxl)
        }
        .fit30ScreenBackground()
        .navigationTitle(exercise.name)
        .navigationBarTitleDisplayMode(.inline)
        .task { viewModel.load() }
        .onChange(of: container.dataVersion) { _, _ in viewModel.load() }
    }

    // MARK: Sections

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(exercise.name)
                .font(.title.bold())
                .fixedSize(horizontal: false, vertical: true)
            Text(exercise.muscleSummary)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            WorkoutChipFlow(spacing: 6) {
                TagChip(text: exercise.difficulty.displayName, symbol: "speedometer", tint: Theme.color(for: exercise.difficulty))
                TagChip(text: exercise.kneeStress.displayName, symbol: "figure.walk", tint: exercise.kneeStress.tint)
                if !exercise.involvesJumping {
                    TagChip(text: "No jumping", symbol: "checkmark", tint: Fit30Palette.success)
                }
                ForEach(exercise.equipment, id: \.self) { item in
                    TagChip(text: item.displayName, symbol: item.symbol, tint: Fit30Palette.water)
                }
            }
        }
    }

    private var prescriptionGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: Theme.Spacing.s), GridItem(.flexible(), spacing: Theme.Spacing.s)], spacing: Theme.Spacing.s) {
            StatTile(
                title: exercise.isUnilateral ? "Sets × Reps (each side)" : "Sets × Reps",
                value: prescription.volumeText,
                symbol: "repeat",
                tint: Theme.accent
            )
            StatTile(title: "Rest", value: "\(prescription.restSeconds)", unit: "sec", symbol: "timer", tint: Fit30Palette.water)
            StatTile(
                title: "Recommended Weight",
                value: prescription.recommendedWeight.map { "\(WeightRange.format($0.minKg))–\(WeightRange.format($0.maxKg))" } ?? "BW",
                unit: prescription.recommendedWeight == nil ? nil : "kg",
                symbol: "dumbbell.fill",
                tint: Fit30Palette.fat,
                caption: prescription.recommendedWeight.map { $0.perHand ? "each hand" : "one dumbbell" } ?? "bodyweight"
            )
            StatTile(title: "Est. Calories", value: "\(prescription.estimatedCalories)", unit: "kcal", symbol: "flame.fill", tint: Fit30Palette.danger)
            StatTile(title: "Est. Duration", value: "\(prescription.estimatedMinutes)", unit: "min", symbol: "clock.fill", tint: Fit30Palette.steps)
            StatTile(title: "Difficulty", value: exercise.difficulty.displayName, symbol: "speedometer", tint: Theme.color(for: exercise.difficulty))
        }
    }

    private var overloadCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Label("Progressive Overload · Week \(prescription.overload.week)", systemImage: "chart.line.uptrend.xyaxis")
                .font(.headline)
                .foregroundStyle(Theme.accent)
            Text(prescription.overload.summary)
                .font(.subheadline.weight(.semibold))
            Text(viewModel.weekSummary)
                .font(.footnote)
                .foregroundStyle(.secondary)
            if exercise.usesDumbbells {
                Text("Load rises by \(WeightRange.format(exercise.weightIncrementKg)) kg every two weeks; even weeks add reps at the same weight.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(tint: Theme.accent)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var adviceCard: some View {
        if let advice = viewModel.advice {
            HStack(alignment: .top, spacing: Theme.Spacing.s) {
                Image(systemName: advice.direction.symbol)
                    .font(.title)
                    .foregroundStyle(adviceTint(advice.direction))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Your next weight: \(WeightRange.format(advice.suggestedKg)) kg")
                        .font(.headline)
                    Text(advice.reason)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
            .glassCard(tint: adviceTint(advice.direction))
            .accessibilityElement(children: .combine)
        } else if let last = viewModel.lastPerformance {
            HStack(spacing: Theme.Spacing.s) {
                Image(systemName: "clock.arrow.circlepath")
                    .font(.title2)
                    .foregroundStyle(Fit30Palette.water)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Last time")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(lastPerformanceText(last))
                        .font(.subheadline.weight(.semibold))
                }
                Spacer(minLength: 0)
            }
            .glassCard()
            .accessibilityElement(children: .combine)
        }
    }

    @ViewBuilder
    private var alternativeCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            Label("Alternative for Knee Pain", systemImage: "arrow.triangle.swap")
                .font(.headline)
                .foregroundStyle(Fit30Palette.warning)

            if let alternative = viewModel.alternative {
                NavigationLink {
                    ExerciseDetailScreen(prescription: alternative)
                } label: {
                    HStack(spacing: Theme.Spacing.s) {
                        Image(systemName: alternative.exercise.symbol)
                            .font(.title2)
                            .foregroundStyle(.white)
                            .frame(width: 48, height: 48)
                            .background(Fit30Palette.warning.gradient, in: RoundedRectangle(cornerRadius: Theme.Radius.small, style: .continuous))
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(alternative.exercise.name)
                                .font(.subheadline.weight(.semibold))
                            Text("\(alternative.volumeText) · \(alternative.weightText)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(alternative.exercise.kneeStress.displayName)
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(alternative.exercise.kneeStress.tint)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.right")
                            .foregroundStyle(.tertiary)
                            .accessibilityHidden(true)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint("Shows the alternative exercise")

                Text("Turn on Knee Pain Mode in the Workout tab to use alternatives automatically.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                Label("Already knee-friendly — no alternative needed. Keep the movement pain-free.", systemImage: "checkmark.shield.fill")
                    .font(.subheadline)
                    .foregroundStyle(Fit30Palette.success)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(tint: Fit30Palette.warning)
    }

    // MARK: Helpers

    private func adviceTint(_ direction: WeightAdvice.Direction) -> Color {
        switch direction {
        case .increase: Fit30Palette.success
        case .hold: Fit30Palette.water
        case .decrease: Fit30Palette.warning
        }
    }

    private func lastPerformanceText(_ performance: ExercisePerformance) -> String {
        let reps = performance.repsPerSet.map(String.init).joined(separator: "/")
        let weight = performance.weightKg.map { "\(WeightRange.format($0)) kg × " } ?? ""
        let feel = performance.feel.map { " · felt \($0.displayName.lowercased())" } ?? ""
        let date = performance.date.formatted(.dateTime.day().month(.abbreviated))
        return "\(weight)\(reps.isEmpty ? "—" : reps) reps\(feel) · \(date)"
    }
}

#Preview("Exercise Detail") {
    let container = AppContainer.preview()
    return NavigationStack {
        ExerciseDetailScreen(prescription: container.workoutDay(1).exercises.first!)
    }
    .environment(container)
    .preferredColorScheme(.dark)
}
