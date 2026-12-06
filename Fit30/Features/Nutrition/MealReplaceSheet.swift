//
//  MealReplaceSheet.swift
//  Fit30
//
//  Lets the user swap a planned meal for another G6PD-safe meal of the same
//  type. Favourites are listed first, then the closest macro matches.
//

import SwiftUI

struct MealReplaceSheet: View {
    let meal: Meal
    let dayNumber: Int
    /// Called with the chosen meal (or the planned meal when resetting).
    let onSelect: (Meal) -> Void

    @Environment(AppContainer.self) private var container
    @Environment(\.dismiss) private var dismiss
    @State private var favorites: Set<String> = []
    @State private var showFavoritesOnly = false
    @State private var searchText = ""

    private var plannedMeal: Meal? {
        container.mealPlanService.plan(forDay: dayNumber)?[meal.type]
    }

    private var candidates: [Meal] {
        let alternatives = container.mealPlanService.alternatives(for: meal, limit: 40)
        let filtered = alternatives.filter { candidate in
            (!showFavoritesOnly || favorites.contains(candidate.id))
                && (searchText.isEmpty || candidate.name.localizedCaseInsensitiveContains(searchText)
                    || candidate.tags.contains { $0.localizedCaseInsensitiveContains(searchText) })
        }
        let favs = filtered.filter { favorites.contains($0.id) }
        let others = filtered.filter { !favorites.contains($0.id) }
        return favs + others
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    currentRow
                } header: {
                    Text("Current \(meal.type.displayName)")
                }

                if let plannedMeal, plannedMeal.id != meal.id {
                    Section {
                        Button {
                            choose(plannedMeal)
                        } label: {
                            Label("Reset to planned: \(plannedMeal.name)", systemImage: "arrow.uturn.backward.circle.fill")
                        }
                        .foregroundStyle(Theme.accent)
                    }
                }

                Section {
                    if candidates.isEmpty {
                        ContentUnavailableView(
                            showFavoritesOnly ? "No favourites yet" : "No matches",
                            systemImage: showFavoritesOnly ? "heart" : "magnifyingglass",
                            description: Text(showFavoritesOnly ? "Tap the heart on a recipe to save it." : "Try another search.")
                        )
                    } else {
                        ForEach(candidates) { candidate in
                            Button {
                                choose(candidate)
                            } label: {
                                ReplacementRow(meal: candidate, reference: meal, isFavorite: favorites.contains(candidate.id))
                            }
                            .buttonStyle(.plain)
                            .swipeActions(edge: .trailing) {
                                Button {
                                    _ = container.mealRepository.toggleFavorite(mealID: candidate.id)
                                    favorites = container.mealRepository.favoriteMealIDs()
                                } label: {
                                    Label(favorites.contains(candidate.id) ? "Unfavourite" : "Favourite", systemImage: "heart")
                                }
                                .tint(Fit30Palette.protein)
                            }
                        }
                    }
                } header: {
                    Text("Alternatives · closest macros first")
                } footer: {
                    Text("Every option is G6PD-safe and keeps the day close to your 2,200–2,400 kcal and 170–190 g protein targets.")
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(Theme.screenBackground)
            .searchable(text: $searchText, prompt: "Search recipes or tags")
            .navigationTitle("Replace \(meal.type.displayName)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Toggle(isOn: $showFavoritesOnly.animation(Theme.Motion.spring)) {
                        Image(systemName: showFavoritesOnly ? "heart.fill" : "heart")
                    }
                    .toggleStyle(.button)
                    .tint(Fit30Palette.protein)
                    .accessibilityLabel("Show favourites only")
                }
            }
            .task { favorites = container.mealRepository.favoriteMealIDs() }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private var currentRow: some View {
        HStack(spacing: Theme.Spacing.s) {
            MealIcon(meal: meal, size: 44)
            VStack(alignment: .leading, spacing: 4) {
                Text(meal.name).font(.subheadline.weight(.semibold))
                HStack(spacing: 6) {
                    Text("\(meal.calories) kcal")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Fit30Palette.calories)
                    MacroChipsRow(protein: meal.protein, carbs: meal.carbs, fat: meal.fat, compact: true)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func choose(_ replacement: Meal) {
        onSelect(replacement)
        dismiss()
    }
}

private struct ReplacementRow: View {
    let meal: Meal
    let reference: Meal
    let isFavorite: Bool

    private var calorieDelta: Int { meal.calories - reference.calories }
    private var proteinDelta: Int { Int((meal.protein - reference.protein).rounded()) }

    var body: some View {
        HStack(spacing: Theme.Spacing.s) {
            MealIcon(meal: meal, size: 44)
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 4) {
                    Text(meal.name)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                    if isFavorite {
                        Image(systemName: "heart.fill")
                            .font(.caption2)
                            .foregroundStyle(Fit30Palette.protein)
                    }
                }
                HStack(spacing: 6) {
                    Text("\(meal.calories) kcal")
                        .foregroundStyle(Fit30Palette.calories)
                    Text(delta(calorieDelta, unit: "kcal"))
                        .foregroundStyle(.secondary)
                    Text("·")
                        .foregroundStyle(.tertiary)
                    Text("P \(Int(meal.protein))g")
                        .foregroundStyle(Fit30Palette.protein)
                    Text(delta(proteinDelta, unit: "g"))
                        .foregroundStyle(.secondary)
                }
                .font(.caption.weight(.semibold).monospacedDigit())
                Label("\(meal.cookingMinutes) min · \(meal.tags.prefix(2).joined(separator: ", "))", systemImage: "timer")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
            Image(systemName: "arrow.triangle.2.circlepath.circle.fill")
                .font(.title3)
                .foregroundStyle(Theme.accent)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityHint("Replaces the current meal")
    }

    private func delta(_ value: Int, unit: String) -> String {
        value == 0 ? "(same)" : "(\(value > 0 ? "+" : "")\(value) \(unit))"
    }
}

#Preview("Replace Meal") {
    let container = AppContainer.preview()
    return Group {
        if let meal = container.mealPlan(forDay: 1)?.lunch {
            MealReplaceSheet(meal: meal, dayNumber: 1) { _ in }
        }
    }
    .environment(container)
    .preferredColorScheme(.dark)
}
