//
//  NutritionComponents.swift
//  Fit30
//
//  Small views shared by the Nutrition screens.
//

import SwiftUI

/// "P 42 · C 55 · F 17" chips.
struct MacroChipsRow: View {
    let protein: Double
    let carbs: Double
    let fat: Double
    var compact = false

    var body: some View {
        HStack(spacing: 6) {
            chip("P", protein, Fit30Palette.protein)
            chip("C", carbs, Fit30Palette.carbs)
            chip("F", fat, Fit30Palette.fat)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Protein \(Int(protein)) grams, carbs \(Int(carbs)) grams, fat \(Int(fat)) grams")
    }

    private func chip(_ letter: String, _ value: Double, _ tint: Color) -> some View {
        HStack(spacing: 3) {
            Text(letter)
                .font(.caption2.weight(.heavy))
            Text("\(Int(value.rounded()))g")
                .font((compact ? Font.caption2 : Font.caption).weight(.semibold).monospacedDigit())
        }
        .foregroundStyle(tint)
        .padding(.horizontal, compact ? 6 : 8)
        .padding(.vertical, compact ? 3 : 4)
        .background(tint.opacity(0.15), in: Capsule())
    }
}

/// Stacked bar showing the share of calories from protein, carbs and fat.
struct CalorieSplitBar: View {
    let macros: MacroTotals

    private var parts: [(String, Double, Color)] {
        let p = macros.protein * 4
        let c = macros.carbs * 4
        let f = macros.fat * 9
        let total = max(p + c + f, 1)
        return [
            ("Protein", p / total, Fit30Palette.protein),
            ("Carbs", c / total, Fit30Palette.carbs),
            ("Fat", f / total, Fit30Palette.fat)
        ]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            GeometryReader { proxy in
                HStack(spacing: 3) {
                    ForEach(parts, id: \.0) { part in
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .fill(part.2)
                            .frame(width: max((proxy.size.width - 6) * part.1, 4))
                    }
                }
            }
            .frame(height: 10)

            HStack {
                ForEach(parts, id: \.0) { part in
                    HStack(spacing: 4) {
                        Circle().fill(part.2).frame(width: 8, height: 8)
                        Text("\(part.0) \(Int((part.1 * 100).rounded()))%")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    if part.0 != "Fat" { Spacer(minLength: 4) }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(parts.map { "\($0.0) \(Int(($0.1 * 100).rounded())) percent of calories" }.joined(separator: ", "))
    }
}

/// Selectable day chip for the 30-day plan.
struct DayChip: View {
    let day: Int
    let date: Date
    let isSelected: Bool
    let isToday: Bool

    var body: some View {
        VStack(spacing: 2) {
            Text(date.formatted(.dateTime.weekday(.abbreviated)).uppercased())
                .font(.caption2.weight(.semibold))
                .foregroundStyle(isSelected ? .white.opacity(0.85) : .secondary)
            Text("\(day)")
                .font(.headline.monospacedDigit())
                .foregroundStyle(isSelected ? .white : .primary)
            Circle()
                .fill(isToday ? (isSelected ? Color.white : Theme.accent) : .clear)
                .frame(width: 5, height: 5)
        }
        .frame(width: 48, height: 64)
        .background {
            RoundedRectangle(cornerRadius: Theme.Radius.small, style: .continuous)
                .fill(isSelected ? AnyShapeStyle(Fit30Palette.workoutGradient) : AnyShapeStyle(.ultraThinMaterial))
        }
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.small, style: .continuous)
                .strokeBorder(.white.opacity(isSelected ? 0 : 0.08), lineWidth: 1)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Day \(day), \(date.formatted(date: .complete, time: .omitted))\(isToday ? ", today" : "")")
        .accessibilityAddTraits(isSelected ? [.isSelected, .isButton] : .isButton)
    }
}

/// Round icon for a meal (food photo placeholder).
struct MealIcon: View {
    let meal: Meal
    var size: CGFloat = 52

    var body: some View {
        let tint = Theme.color(for: meal.type)
        Image(systemName: meal.symbol)
            .font(.system(size: size * 0.42, weight: .semibold))
            .foregroundStyle(tint)
            .frame(width: size, height: size)
            .background(
                RoundedRectangle(cornerRadius: size * 0.3, style: .continuous)
                    .fill(LinearGradient(colors: [tint.opacity(0.32), tint.opacity(0.08)], startPoint: .topLeading, endPoint: .bottomTrailing))
            )
            .accessibilityHidden(true)
    }
}

/// G6PD status pill for a meal.
struct G6PDStatusTag: View {
    let risk: G6PDRisk

    var body: some View {
        TagChip(
            text: risk == .safe ? "G6PD-safe" : risk.displayName,
            symbol: risk.symbol,
            tint: Theme.color(for: risk)
        )
    }
}

#Preview("Nutrition Components") {
    VStack(spacing: 16) {
        MacroChipsRow(protein: 42, carbs: 55, fat: 17)
        CalorieSplitBar(macros: MacroTotals(protein: 185, carbs: 215, fat: 68))
        HStack {
            DayChip(day: 3, date: .now, isSelected: true, isToday: true)
            DayChip(day: 4, date: .now.adding(days: 1), isSelected: false, isToday: false)
        }
        if let meal = MealLibrary.all.first {
            MealIcon(meal: meal)
        }
        G6PDStatusTag(risk: .safe)
    }
    .padding()
    .fit30ScreenBackground()
    .preferredColorScheme(.dark)
}
