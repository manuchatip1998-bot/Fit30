//
//  WaterWidget.swift
//  Fit30Widgets
//
//  Hydration progress with interactive quick-add buttons (iOS 17+).
//

import SwiftUI
import WidgetKit
import AppIntents

struct WaterWidget: Widget {
    let kind = "Fit30Water"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Fit30TimelineProvider()) { entry in
            WaterWidgetView(entry: entry)
        }
        .configurationDisplayName("Water")
        .description("Track today's water and log a glass right from your Home Screen.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular, .accessoryInline])
    }
}

struct WaterWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: Fit30Entry

    private var snapshot: Fit30Snapshot { entry.snapshot }
    private var tint: Color { Fit30Palette.water }

    private var accessibilityText: String {
        "Water \(WidgetFormat.liters(snapshot.waterMl)) of \(WidgetFormat.liters(snapshot.waterGoalMl)). \(WidgetFormat.liters(snapshot.waterRemainingMl)) remaining."
    }

    var body: some View {
        content
            .widgetURL(DeepLink.water.url)
            .fit30WidgetBackground(glow: tint)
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
            WidgetHeader(title: "Water", symbol: "drop.fill", tint: tint)
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(WidgetFormat.litersShort(snapshot.waterMl))
                    .font(.title.bold().monospacedDigit())
                    .contentTransition(.numericText())
                Text("/ \(WidgetFormat.litersShort(snapshot.waterGoalMl)) L")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(accessibilityText)
            WidgetBar(progress: snapshot.waterProgress, tint: tint, height: 7)
            Spacer(minLength: 0)
            HStack(spacing: 6) {
                quickAddButton(250)
                quickAddButton(500)
            }
        }
    }

    private var medium: some View {
        HStack(spacing: 16) {
            ZStack {
                WidgetRing(progress: snapshot.waterProgress, tint: tint, lineWidth: 12)
                VStack(spacing: 0) {
                    Image(systemName: "drop.fill")
                        .font(.title3)
                        .foregroundStyle(tint)
                    Text(WidgetFormat.percent(snapshot.waterProgress))
                        .font(.headline.monospacedDigit())
                        .contentTransition(.numericText())
                }
            }
            .frame(width: 110)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(accessibilityText)

            VStack(alignment: .leading, spacing: 6) {
                WidgetHeader(title: "Hydration", symbol: "drop.fill", tint: tint)
                Text("\(WidgetFormat.liters(snapshot.waterMl)) of \(WidgetFormat.liters(snapshot.waterGoalMl))")
                    .font(.headline.monospacedDigit())
                    .contentTransition(.numericText())
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Text(snapshot.waterRemainingMl == 0 ? "Goal reached 🎉" : "\(WidgetFormat.number(snapshot.waterRemainingMl)) ml to go")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer(minLength: 0)
                HStack(spacing: 6) {
                    quickAddButton(250)
                    quickAddButton(500)
                    quickAddButton(750)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func quickAddButton(_ amount: Int) -> some View {
        Button(intent: AddWaterIntent(amountMl: amount)) {
            Text("+\(amount)")
                .font(.caption.weight(.bold).monospacedDigit())
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, minHeight: 30)
                .background(tint.opacity(0.35), in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Add \(amount) milliliters of water")
    }

    // MARK: Lock screen

    private var circular: some View {
        Gauge(value: snapshot.waterProgress) {
            Image(systemName: "drop.fill")
        } currentValueLabel: {
            Text(WidgetFormat.litersShort(snapshot.waterMl))
                .monospacedDigit()
        }
        .gaugeStyle(.accessoryCircular)
        .widgetAccentable()
        .accessibilityLabel(accessibilityText)
    }

    private var rectangular: some View {
        VStack(alignment: .leading, spacing: 2) {
            Label("Water", systemImage: "drop.fill")
                .font(.headline)
                .widgetAccentable()
            Text("\(WidgetFormat.litersShort(snapshot.waterMl)) / \(WidgetFormat.litersShort(snapshot.waterGoalMl)) L")
                .font(.caption.monospacedDigit())
                .contentTransition(.numericText())
            Gauge(value: snapshot.waterProgress) {
                EmptyView()
            }
            .gaugeStyle(.accessoryLinearCapacity)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    private var inline: some View {
        Label("\(WidgetFormat.litersShort(snapshot.waterMl)) / \(WidgetFormat.litersShort(snapshot.waterGoalMl)) L", systemImage: "drop.fill")
            .accessibilityLabel(accessibilityText)
    }
}

#Preview {
    WaterWidgetView(entry: .placeholder)
        .frame(width: 340, height: 160)
        .background(Fit30Palette.background)
}
