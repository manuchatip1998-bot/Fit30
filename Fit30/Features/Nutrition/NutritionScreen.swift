//
//  NutritionScreen.swift
//  Fit30
//
//  Nutrition tab: day selector (1–30), calories & macros, four meal cards
//  with eaten tracking and replacement, shopping list and supplements.
//

import SwiftUI

struct NutritionScreen: View {
    @Environment(AppContainer.self) private var container

    var body: some View {
        NutritionView(viewModel: NutritionViewModel(container: container))
    }
}

struct NutritionView: View {
    @Environment(AppContainer.self) private var container
    @State private var viewModel: NutritionViewModel
    @State private var path: [NutritionRoute] = []

    init(viewModel: NutritionViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.l) {
                    DaySelectorStrip(viewModel: viewModel)

                    NutritionDaySummaryCard(viewModel: viewModel)

                    if viewModel.hasG6PD {
                        SafetyBanner(
                            kind: .g6pd,
                            title: "G6PD-safe meal plan",
                            message: "No fava (broad) beans, peanuts or soy-bean products in any recipe. Always check supplements before use."
                        )
                    }

                    SectionHeader(
                        title: viewModel.isToday ? "Today's Meals" : "Day \(viewModel.selectedDay) Meals",
                        subtitle: "\(viewModel.eatenCount) of 4 eaten · tap a meal for the recipe"
                    )

                    if viewModel.orderedMeals.isEmpty {
                        ContentUnavailableView("No meal plan", systemImage: "fork.knife", description: Text("The meal library is empty."))
                    } else {
                        ForEach(viewModel.orderedMeals) { meal in
                            MealPlanCard(
                                meal: meal,
                                dayNumber: viewModel.selectedDay,
                                isEaten: viewModel.isEaten(meal.type),
                                isSwapped: viewModel.isSwapped(meal.type),
                                isFavorite: viewModel.isFavorite(meal),
                                onToggleEaten: { withAnimation(Theme.Motion.spring) { viewModel.toggleEaten(meal) } },
                                onReplace: { viewModel.replacingMeal = meal },
                                onReset: { withAnimation(Theme.Motion.spring) { viewModel.resetToPlan(meal.type) } }
                            )
                            .transition(.opacity.combined(with: .scale(scale: 0.98)))
                        }
                    }

                    NutritionLinksSection(viewModel: viewModel)
                }
                .padding(.horizontal, Theme.Spacing.m)
                .padding(.bottom, Theme.Spacing.xxl)
            }
            .fit30ScreenBackground()
            .navigationTitle("Nutrition")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink(value: NutritionRoute.shopping(viewModel.weekRange)) {
                        Image(systemName: "cart.fill")
                    }
                    .accessibilityLabel("Shopping list for this week")
                }
                ToolbarItem(placement: .topBarLeading) {
                    if !viewModel.isToday {
                        Button("Today") {
                            withAnimation(Theme.Motion.spring) { viewModel.select(day: viewModel.todayDayNumber) }
                        }
                    }
                }
            }
            .navigationDestination(for: NutritionRoute.self) { route in
                switch route {
                case .meal(let meal, let day):
                    MealDetailScreen(meal: meal, dayNumber: day)
                case .shopping(let range):
                    ShoppingListScreen(dayRange: range)
                case .supplements:
                    SupplementsScreen()
                }
            }
            .sheet(item: $viewModel.replacingMeal) { meal in
                MealReplaceSheet(meal: meal, dayNumber: viewModel.selectedDay) { replacement in
                    viewModel.replace(type: meal.type, with: replacement)
                }
            }
            .sensoryFeedback(.selection, trigger: viewModel.selectedDay)
            .sensoryFeedback(.success, trigger: viewModel.eatenCount) { old, new in new > old }
        }
        .task { viewModel.load() }
        .onChange(of: container.dataVersion) { _, _ in viewModel.reload() }
    }
}

// MARK: - Day selector

private struct DaySelectorStrip: View {
    let viewModel: NutritionViewModel

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: Theme.Spacing.xs) {
                    ForEach(1...WorkoutProgramService.totalDays, id: \.self) { day in
                        Button {
                            withAnimation(Theme.Motion.spring) { viewModel.select(day: day) }
                        } label: {
                            DayChip(
                                day: day,
                                date: viewModel.date(forDay: day),
                                isSelected: day == viewModel.selectedDay,
                                isToday: day == viewModel.todayDayNumber
                            )
                        }
                        .buttonStyle(.plain)
                        .id(day)
                    }
                }
                .padding(.vertical, 4)
            }
            .onAppear { proxy.scrollTo(viewModel.selectedDay, anchor: .center) }
            .onChange(of: viewModel.selectedDay) { _, day in
                withAnimation(Theme.Motion.spring) { proxy.scrollTo(day, anchor: .center) }
            }
        }
    }
}

// MARK: - Summary

private struct NutritionDaySummaryCard: View {
    let viewModel: NutritionViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.m) {
            HStack(spacing: Theme.Spacing.m) {
                ZStack {
                    ProgressRing(progress: viewModel.calorieProgress, color: Fit30Palette.calories, lineWidth: 12)
                    VStack(spacing: 0) {
                        Text("\(viewModel.caloriesRemaining)")
                            .font(.title2.bold().monospacedDigit())
                            .contentTransition(.numericText())
                        Text("kcal left")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(width: 112, height: 112)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(viewModel.caloriesRemaining) calories remaining of \(viewModel.calorieTarget)")

                VStack(alignment: .leading, spacing: 6) {
                    Text("Eaten")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("\(viewModel.caloriesEaten)")
                            .font(.title.bold().monospacedDigit())
                            .contentTransition(.numericText())
                        Text("/ \(viewModel.calorieTarget) kcal")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    Text("Plan: \(viewModel.plannedTotals.calories) kcal")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Theme.accent)
                    MacroChipsRow(
                        protein: viewModel.plannedTotals.protein,
                        carbs: viewModel.plannedTotals.carbs,
                        fat: viewModel.plannedTotals.fat,
                        compact: true
                    )
                }
                Spacer(minLength: 0)
            }

            VStack(spacing: Theme.Spacing.s) {
                MacroProgressBar(title: "Protein", current: viewModel.eatenTotals.protein, target: Double(viewModel.proteinTarget), tint: Fit30Palette.protein)
                MacroProgressBar(title: "Carbs", current: viewModel.eatenTotals.carbs, target: Double(viewModel.carbsTarget), tint: Fit30Palette.carbs)
                MacroProgressBar(title: "Fat", current: viewModel.eatenTotals.fat, target: Double(viewModel.fatTarget), tint: Fit30Palette.fat)
            }
        }
        .glassCard()
    }
}

// MARK: - Meal card

private struct MealPlanCard: View {
    let meal: Meal
    let dayNumber: Int
    let isEaten: Bool
    let isSwapped: Bool
    let isFavorite: Bool
    let onToggleEaten: () -> Void
    let onReplace: () -> Void
    let onReset: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            NavigationLink(value: NutritionRoute.meal(meal, dayNumber: dayNumber)) {
                HStack(alignment: .top, spacing: Theme.Spacing.s) {
                    MealIcon(meal: meal)
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 6) {
                            Label(meal.type.displayName, systemImage: meal.type.symbol)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Theme.color(for: meal.type))
                            if isSwapped {
                                TagChip(text: "Swapped", symbol: "arrow.triangle.2.circlepath", tint: Fit30Palette.water)
                            }
                            if isFavorite {
                                Image(systemName: "heart.fill")
                                    .font(.caption)
                                    .foregroundStyle(Fit30Palette.protein)
                                    .accessibilityLabel("Favourite")
                            }
                        }
                        Text(meal.name)
                            .font(.headline)
                            .foregroundStyle(.primary)
                            .multilineTextAlignment(.leading)
                            .strikethrough(isEaten, color: .secondary)
                        HStack(spacing: Theme.Spacing.xs) {
                            Label("\(meal.calories) kcal", systemImage: "flame.fill")
                                .foregroundStyle(Fit30Palette.calories)
                            Label("\(meal.cookingMinutes) min", systemImage: "timer")
                                .foregroundStyle(.secondary)
                        }
                        .font(.caption.weight(.semibold))
                        MacroChipsRow(protein: meal.protein, carbs: meal.carbs, fat: meal.fat, compact: true)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.tertiary)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint("Opens the recipe")

            HStack(spacing: Theme.Spacing.xs) {
                Button(action: onToggleEaten) {
                    Label(isEaten ? "Eaten" : "Mark eaten", systemImage: isEaten ? "checkmark.circle.fill" : "circle")
                        .contentTransition(.symbolEffect(.replace))
                }
                .buttonStyle(PillButtonStyle(tint: Fit30Palette.success, isSelected: isEaten))
                .accessibilityLabel(isEaten ? "\(meal.name) eaten. Double tap to undo" : "Mark \(meal.name) as eaten")

                Button(action: onReplace) {
                    Label("Replace", systemImage: "arrow.triangle.2.circlepath")
                }
                .buttonStyle(PillButtonStyle(tint: Theme.accent))

                if isSwapped {
                    Button(action: onReset) {
                        Label("Reset", systemImage: "arrow.uturn.backward")
                    }
                    .buttonStyle(PillButtonStyle(tint: .secondary))
                    .accessibilityLabel("Reset to planned meal")
                }
                Spacer(minLength: 0)
            }
        }
        .glassCard(tint: isEaten ? Fit30Palette.success : nil)
        .opacity(isEaten ? 0.85 : 1)
    }
}

// MARK: - Links

private struct NutritionLinksSection: View {
    let viewModel: NutritionViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            SectionHeader(title: "Plan Ahead")
            NavigationLink(value: NutritionRoute.shopping(viewModel.selectedDay...viewModel.selectedDay)) {
                linkRow(title: "Shopping List — Day \(viewModel.selectedDay)", subtitle: "Ingredients for this day's 4 meals", symbol: "cart.fill", tint: Fit30Palette.steps)
            }
            NavigationLink(value: NutritionRoute.shopping(viewModel.weekRange)) {
                linkRow(title: "Shopping List — Days \(viewModel.weekRange.lowerBound)–\(viewModel.weekRange.upperBound)", subtitle: "Buy once for the whole week", symbol: "basket.fill", tint: Fit30Palette.water)
            }
            NavigationLink(value: NutritionRoute.supplements) {
                linkRow(title: "Supplements", subtitle: "G6PD safety check before any supplement", symbol: "pills.fill", tint: Fit30Palette.danger)
            }
        }
        .buttonStyle(.plain)
    }

    private func linkRow(title: String, subtitle: String, symbol: String, tint: Color) -> some View {
        HStack(spacing: Theme.Spacing.s) {
            Image(systemName: symbol)
                .font(.headline)
                .foregroundStyle(tint)
                .frame(width: 40, height: 40)
                .background(tint.opacity(0.16), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .glassCard(padding: Theme.Spacing.s, cornerRadius: Theme.Radius.medium)
        .accessibilityElement(children: .combine)
    }
}

#Preview("Nutrition") {
    NutritionScreen()
        .environment(AppContainer.preview())
        .preferredColorScheme(.dark)
}
