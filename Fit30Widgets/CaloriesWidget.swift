//
//  CaloriesWidget.swift
//  Fit30Widgets
//
//  Calories and protein remaining for today.
//

import SwiftUI
import WidgetKit

struct CaloriesWidget: Widget {
    let kind = "Fit30Calories"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Fit30TimelineProvider()) { entry in
            CaloriesWidgetView(entry: entry)
        }
        .configurationDisplayName("Calories & Protein")
        .description("Calories and protein remaining in today's Fit30 plan.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular, .accessoryInline])
    }
}

struct CaloriesWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: Fit30Entry

    private var snapshot: Fit30Snapshot { entry.snapshot }
    private var tint: Color { Fit30Palette.calories }

    private var accessibilityText: String {
        "\(snapshot.caloriesRemaining) calories remaining of \(snapshot.calorieTarget). \(snapshot.proteinRemaining) grams of protein remaining."
    }

    var body: some View {
        content
            .widgetURL(DeepLink.nutrition.url)
            .fit30WidgetBackground(glow: tint)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(accessibilityText)
    }

    @ViewBuilder
    private var content: some View {
        switch family {
        case .accessoryCircular:
            circular
        case .accessoryRectangular:
            rectangular
        case .accessoryInline:
            inline
        case .systemMedium:
            medium
        default:
            small
        }
    }

    // MARK: Home screen

    private var small: some View {
        VStack(alignment: .leading, spacing: 6) {
            WidgetHeader(title: "Calories", symbol: "flame.fill", tint: tint)
            ZStack {
                WidgetRing(progress: snapshot.calorieProgress, tint: tint, lineWidth: 9)
                VStack(spacing: 0) {
                    Text(WidgetFormat.number(snapshot.caloriesRemaining))
                        .font(.headline.monospacedDigit())
                        .contentTransition(.numericText())
                        .minimumScaleFactor(0.7)
                    Text("kcal left")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity)
            proteinRow
        }
    }

    private var medium: some View {
        HStack(spacing: 16) {
            ZStack {
                WidgetRing(progress: snapshot.calorieProgress, tint: tint, lineWidth: 12)
                VStack(spacing: 0) {
                    Text(WidgetFormat.number(snapshot.caloriesRemaining))
                        .font(.title3.bold().monospacedDigit())
                        .contentTransition(.numericText())
                    Text("kcal left")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 110)

            VStack(alignment: .leading, spacing: 8) {
                WidgetHeader(title: "Today's Nutrition", symbol: "fork.knife", tint: tint)
                macroRow(title: "Calories", value: snapshot.caloriesConsumed, target: snapshot.calorieTarget, unit: "kcal", progress: snapshot.calorieProgress, tint: tint)
                macroRow(title: "Protein", value: snapshot.proteinConsumed, target: snapshot.proteinTarget, unit: "g", progress: snapshot.proteinProgress, tint: Fit30Palette.protein)
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .foregroundStyle(Fit30Palette.carbs)
                    Text("Daily score \(snapshot.dailyScore)")
                        .monospacedDigit()
                        .contentTransition(.numericText())
                }
                .font(.caption2.weight(.semibold))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var proteinRow: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack {
                Text("Protein")
                Spacer()
                Text("\(snapshot.proteinRemaining) g left")
                    .monospacedDigit()
                    .contentTransition(.numericText())
            }
            .font(.caption2)
            .foregroundStyle(.secondary)
            WidgetBar(progress: snapshot.proteinProgress, tint: Fit30Palette.protein, height: 5)
        }
    }

    private func macroRow(title: String, value: Int, target: Int, unit: String, progress: Double, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack {
                Text(title)
                    .font(.caption.weight(.semibold))
                Spacer()
                Text("\(WidgetFormat.number(value)) / \(WidgetFormat.number(target)) \(unit)")
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(.secondary)
                    .contentTransition(.numericText())
            }
            WidgetBar(progress: progress, tint: tint, height: 6)
        }
    }

    // MARK: Lock screen

    private var circular: some View {
        Gauge(value: snapshot.calorieProgress) {
            Image(systemName: "flame.fill")
        } currentValueLabel: {
            Text("\(snapshot.caloriesRemaining)")
                .monospacedDigit()
                .minimumScaleFactor(0.5)
        }
        .gaugeStyle(.accessoryCircular)
        .widgetAccentable()
    }

    private var rectangular: some View {
        VStack(alignment: .leading, spacing: 2) {
            Label("\(WidgetFormat.number(snapshot.caloriesRemaining)) kcal left", systemImage: "flame.fill")
                .font(.headline)
                .widgetAccentable()
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text("Protein \(snapshot.proteinConsumed)/\(snapshot.proteinTarget) g")
                .font(.caption.monospacedDigit())
                .contentTransition(.numericText())
            Gauge(value: snapshot.calorieProgress) {
                EmptyView()
            }
            .gaugeStyle(.accessoryLinearCapacity)
        }
    }

    private var inline: some View {
        Label("\(snapshot.caloriesRemaining) kcal · \(snapshot.proteinRemaining) g P left", systemImage: "fork.knife")
    }
}

#Preview {
    CaloriesWidgetView(entry: .placeholder)
        .frame(width: 340, height: 160)
        .background(Fit30Palette.background)
}
