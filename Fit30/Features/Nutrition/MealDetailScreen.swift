//
//  MealDetailScreen.swift
//  Fit30
//
//  Recipe detail: hero, macros, cooking time, ingredients, steps,
//  favourite, G6PD status, mark eaten and replace.
//

import SwiftUI

@MainActor
@Observable
final class MealDetailViewModel {
    @ObservationIgnored private let container: AppContainer
    let dayNumber: Int

    private(set) var meal: Meal
    private(set) var isFavorite = false
    private(set) var isEaten = false
    /// `true` when this recipe is the one currently assigned to the slot.
    private(set) var isInPlanSlot = false
    private(set) var risk: G6PDRisk = .safe
    private(set) var flagged: [(ingredient: Ingredient, risk: G6PDRisk)] = []
    private(set) var hasG6PD = true
    var completedSteps: Set<Int> = []
    var isReplacing = false

    init(container: AppContainer, meal: Meal, dayNumber: Int) {
        self.container = container
        self.meal = meal
        self.dayNumber = dayNumber
    }

    var date: Date { container.date(forDay: dayNumber) }

    func load() {
        isFavorite = container.mealRepository.favoriteMealIDs().contains(meal.id)
        let slotLog = container.mealRepository.logs(on: date).first { $0.mealType == meal.type }
        let currentID = container.mealPlan(forDay: dayNumber)?[meal.type].id
        isInPlanSlot = currentID == meal.id
        isEaten = (slotLog?.isEaten ?? false) && slotLog?.mealID == meal.id
        risk = container.g6pdSafety.risk(for: meal)
        flagged = container.g6pdSafety.flaggedIngredients(in: meal)
        hasG6PD = container.profile.hasG6PD
    }

    private var plannedID: String {
        container.mealPlanService.plan(forDay: dayNumber)?[meal.type].id ?? meal.id
    }

    func toggleFavorite() {
        isFavorite = container.mealRepository.toggleFavorite(mealID: meal.id)
        container.haptics.play(.selection)
    }

    /// Marks this recipe as eaten for its slot (assigning it to the slot if needed).
    func toggleEaten() {
        let newValue = !isEaten
        container.mealRepository.setEaten(newValue, meal: meal, plannedMealID: plannedID, dayNumber: dayNumber, date: date)
        if newValue, container.profile.healthKitEnabled {
            let health = container.health
            let meal = meal
            let when = Calendar.current.isDateInToday(date) ? Date.now : Date.at(minutes: meal.type.defaultReminderMinutes, on: date)
            Task { try? await health.saveMeal(calories: meal.calories, protein: meal.protein, carbs: meal.carbs, fat: meal.fat, date: when) }
        }
        container.haptics.play(newValue ? .success : .light)
        container.notifyDataChanged()
        container.evaluateProgress()
        load()
    }

    func replace(with replacement: Meal) {
        if replacement.id == plannedID {
            container.mealRepository.resetSwap(type: meal.type, date: date)
        } else {
            container.mealRepository.swap(to: replacement, plannedMealID: plannedID, dayNumber: dayNumber, date: date)
        }
        meal = replacement
        completedSteps = []
        container.haptics.play(.medium)
        container.notifyDataChanged()
        load()
    }

    func toggleStep(_ index: Int) {
        if completedSteps.contains(index) {
            completedSteps.remove(index)
        } else {
            completedSteps.insert(index)
        }
    }
}

struct MealDetailScreen: View {
    let meal: Meal
    let dayNumber: Int
    @Environment(AppContainer.self) private var container

    init(meal: Meal, dayNumber: Int) {
        self.meal = meal
        self.dayNumber = dayNumber
    }

    var body: some View {
        MealDetailView(viewModel: MealDetailViewModel(container: container, meal: meal, dayNumber: dayNumber))
    }
}

struct MealDetailView: View {
    @Environment(AppContainer.self) private var container
    @State private var viewModel: MealDetailViewModel

    init(viewModel: MealDetailViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    private var meal: Meal { viewModel.meal }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.l) {
                hero
                macroCard
                if viewModel.hasG6PD || viewModel.risk != .safe {
                    g6pdCard
                }
                ingredientsCard
                stepsCard
                actionButtons
            }
            .padding(.horizontal, Theme.Spacing.m)
            .padding(.bottom, Theme.Spacing.xxl)
        }
        .fit30ScreenBackground()
        .navigationTitle(meal.type.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    withAnimation(Theme.Motion.bouncy) { viewModel.toggleFavorite() }
                } label: {
                    Image(systemName: viewModel.isFavorite ? "heart.fill" : "heart")
                        .foregroundStyle(Fit30Palette.protein)
                        .symbolEffect(.bounce, value: viewModel.isFavorite)
                }
                .accessibilityLabel(viewModel.isFavorite ? "Remove from favourites" : "Save to favourites")
            }
            ToolbarItem(placement: .topBarTrailing) {
                ShareLink(item: shareText) {
                    Image(systemName: "square.and.arrow.up")
                }
                .accessibilityLabel("Share recipe")
            }
        }
        .sheet(isPresented: $viewModel.isReplacing) {
            MealReplaceSheet(meal: meal, dayNumber: viewModel.dayNumber) { replacement in
                withAnimation(Theme.Motion.spring) { viewModel.replace(with: replacement) }
            }
        }
        .sensoryFeedback(.selection, trigger: viewModel.completedSteps)
        .task { viewModel.load() }
        .onChange(of: container.dataVersion) { _, _ in viewModel.load() }
    }

    // MARK: Sections

    private var hero: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            ExerciseMediaPlaceholder(
                symbol: meal.symbol,
                tint: Theme.color(for: meal.type),
                height: 190,
                caption: "Recipe photo placeholder"
            )
            Text(meal.name)
                .font(.largeTitle.bold())
                .fixedSize(horizontal: false, vertical: true)
            Text(meal.summary)
                .font(.body)
                .foregroundStyle(.secondary)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    TagChip(text: "\(meal.cookingMinutes) min", symbol: "timer", tint: Fit30Palette.water)
                    TagChip(text: "Day \(viewModel.dayNumber)", symbol: "calendar", tint: Theme.accent)
                    G6PDStatusTag(risk: viewModel.risk)
                    ForEach(meal.tags, id: \.self) { tag in
                        TagChip(text: tag, tint: .secondary)
                    }
                }
            }
        }
    }

    private var macroCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.m) {
            HStack(alignment: .firstTextBaseline) {
                Text("\(meal.calories)")
                    .font(.system(size: 44, weight: .bold, design: .rounded).monospacedDigit())
                    .foregroundStyle(Fit30Palette.calories)
                    .contentTransition(.numericText())
                Text("kcal")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                Label("1 serving", systemImage: "person.fill")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            HStack(spacing: Theme.Spacing.s) {
                macroTile("Protein", meal.protein, Fit30Palette.protein)
                macroTile("Carbs", meal.carbs, Fit30Palette.carbs)
                macroTile("Fat", meal.fat, Fit30Palette.fat)
            }
            CalorieSplitBar(macros: meal.macros)
        }
        .glassCard()
    }

    private func macroTile(_ title: String, _ grams: Double, _ tint: Color) -> some View {
        VStack(spacing: 4) {
            Text("\(Int(grams.rounded()))g")
                .font(.title3.bold().monospacedDigit())
                .foregroundStyle(tint)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.s)
        .background(tint.opacity(0.12), in: RoundedRectangle(cornerRadius: Theme.Radius.small, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private var g6pdCard: some View {
        Group {
            if viewModel.flagged.isEmpty {
                SafetyBanner(
                    kind: .info,
                    title: "G6PD-safe recipe",
                    message: "No fava (broad) beans, peanuts, soy-bean products or other flagged ingredients."
                )
            } else {
                SafetyBanner(
                    kind: viewModel.risk == .avoid ? .g6pd : .warning,
                    title: viewModel.risk == .avoid ? "Not safe with G6PD deficiency" : "Check with your doctor",
                    message: "Flagged: " + viewModel.flagged.map { "\($0.ingredient.name) (\($0.risk.displayName.lowercased()))" }.joined(separator: ", ")
                )
            }
        }
    }

    private var ingredientsCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            SectionHeader(title: "Ingredients", subtitle: "\(meal.ingredients.count) items")
            ForEach(Array(meal.ingredients.enumerated()), id: \.offset) { _, ingredient in
                HStack(spacing: Theme.Spacing.s) {
                    Image(systemName: ingredient.category.symbol)
                        .font(.footnote)
                        .foregroundStyle(Theme.accent)
                        .frame(width: 24)
                        .accessibilityHidden(true)
                    Text(ingredient.name)
                        .font(.subheadline)
                    Spacer()
                    Text(ingredient.displayQuantity)
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 2)
                .accessibilityElement(children: .combine)
                if ingredient != meal.ingredients.last {
                    Divider().opacity(0.4)
                }
            }
        }
        .glassCard()
    }

    private var stepsCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            SectionHeader(title: "Cooking", subtitle: "Tap a step when it's done")
            ForEach(Array(meal.instructions.enumerated()), id: \.offset) { index, step in
                let done = viewModel.completedSteps.contains(index)
                Button {
                    withAnimation(Theme.Motion.quick) { viewModel.toggleStep(index) }
                } label: {
                    HStack(alignment: .top, spacing: Theme.Spacing.s) {
                        ZStack {
                            Circle()
                                .fill(done ? Fit30Palette.success : Theme.accent.opacity(0.18))
                                .frame(width: 28, height: 28)
                            if done {
                                Image(systemName: "checkmark")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(.white)
                            } else {
                                Text("\(index + 1)")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(Theme.accent)
                            }
                        }
                        Text(step)
                            .font(.subheadline)
                            .foregroundStyle(done ? .secondary : .primary)
                            .strikethrough(done, color: .secondary)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Step \(index + 1): \(step)")
                .accessibilityValue(done ? "Done" : "Not done")
            }
        }
        .glassCard()
    }

    private var actionButtons: some View {
        VStack(spacing: Theme.Spacing.s) {
            Button {
                withAnimation(Theme.Motion.spring) { viewModel.toggleEaten() }
            } label: {
                Label(
                    viewModel.isEaten ? "Eaten — tap to undo" : (viewModel.isInPlanSlot ? "Mark as Eaten" : "Eat This Instead"),
                    systemImage: viewModel.isEaten ? "checkmark.circle.fill" : "fork.knife"
                )
            }
            .buttonStyle(PrimaryButtonStyle(tint: viewModel.isEaten ? Fit30Palette.success : Theme.accent))

            HStack(spacing: Theme.Spacing.s) {
                Button {
                    viewModel.isReplacing = true
                } label: {
                    Label("Replace", systemImage: "arrow.triangle.2.circlepath")
                }
                .buttonStyle(SecondaryButtonStyle())

                Button {
                    withAnimation(Theme.Motion.bouncy) { viewModel.toggleFavorite() }
                } label: {
                    Label(viewModel.isFavorite ? "Saved" : "Save Favorite", systemImage: viewModel.isFavorite ? "heart.fill" : "heart")
                }
                .buttonStyle(SecondaryButtonStyle(tint: Fit30Palette.protein))
            }
        }
    }

    private var shareText: String {
        var lines = ["\(meal.name) — \(meal.calories) kcal · P \(Int(meal.protein))g · C \(Int(meal.carbs))g · F \(Int(meal.fat))g", ""]
        lines.append("Ingredients:")
        lines += meal.ingredients.map { "• \($0.displayQuantity) \($0.name)" }
        lines.append("")
        lines.append("Steps:")
        lines += meal.instructions.enumerated().map { "\($0.offset + 1). \($0.element)" }
        lines.append("")
        lines.append("Shared from Fit30")
        return lines.joined(separator: "\n")
    }
}

#Preview("Meal Detail") {
    let container = AppContainer.preview()
    return NavigationStack {
        if let meal = container.mealPlan(forDay: 1)?.dinner {
            MealDetailScreen(meal: meal, dayNumber: 1)
        }
    }
    .environment(container)
    .preferredColorScheme(.dark)
}
