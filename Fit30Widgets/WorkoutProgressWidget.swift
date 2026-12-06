//
//  WorkoutProgressWidget.swift
//  Fit30Widgets
//
//  Today's workout progress + 30-day program completion.
//

import SwiftUI
import WidgetKit

struct WorkoutProgressWidget: Widget {
    let kind = "Fit30WorkoutProgress"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Fit30TimelineProvider()) { entry in
            WorkoutProgressWidgetView(entry: entry)
        }
        .configurationDisplayName("Workout Progress")
        .description("Today's Fit30 workout and your 30-day program progress.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular, .accessoryInline])
    }
}

struct WorkoutProgressWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: Fit30Entry

    private var snapshot: Fit30Snapshot { entry.snapshot }
    private var tint: Color { Fit30Palette.workout }

    private var statusText: String {
        snapshot.workoutCompleted
            ? "Completed"
            : "\(snapshot.exercisesCompleted)/\(snapshot.exercisesTotal) exercises"
    }

    private var accessibilityText: String {
        "Day \(snapshot.dayNumber) of \(snapshot.totalDays). \(snapshot.workoutTitle). \(statusText). Streak \(snapshot.streak) days."
    }

    var body: some View {
        content
            .widgetURL(DeepLink.workout.url)
            .fit30WidgetBackground()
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
            WidgetHeader(title: "Day \(snapshot.dayNumber)/\(snapshot.totalDays)", symbol: "calendar", tint: tint)
            ZStack {
                WidgetRing(progress: snapshot.exerciseProgress, tint: tint, lineWidth: 9)
                Image(systemName: snapshot.workoutCompleted ? "checkmark" : snapshot.workoutSymbol)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(snapshot.workoutCompleted ? Fit30Palette.success : .white)
            }
            .frame(maxWidth: .infinity)
            Text(snapshot.workoutFocus)
                .font(.headline)
                .lineLimit(1)
            Text(statusText)
                .font(.caption2.monospacedDigit())
                .foregroundStyle(.secondary)
                .contentTransition(.numericText())
        }
    }

    private var medium: some View {
        HStack(spacing: 16) {
            ZStack {
                WidgetRing(progress: snapshot.exerciseProgress, tint: tint, lineWidth: 12)
                VStack(spacing: 0) {
                    Text(WidgetFormat.percent(snapshot.exerciseProgress))
                        .font(.title3.bold().monospacedDigit())
                        .contentTransition(.numericText())
                    Text("today")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 110)

            VStack(alignment: .leading, spacing: 6) {
                WidgetHeader(title: "Day \(snapshot.dayNumber) of \(snapshot.totalDays)", symbol: snapshot.workoutSymbol, tint: tint)
                Text(snapshot.workoutTitle)
                    .font(.headline)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Text(statusText)
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(snapshot.workoutCompleted ? Fit30Palette.success : .secondary)
                    .contentTransition(.numericText())

                VStack(alignment: .leading, spacing: 3) {
                    HStack {
                        Text("Program")
                        Spacer()
                        Text(WidgetFormat.percent(snapshot.programCompletion))
                            .monospacedDigit()
                            .contentTransition(.numericText())
                    }
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    WidgetBar(progress: snapshot.programCompletion, tint: tint)
                }

                HStack(spacing: 10) {
                    Label("\(snapshot.streak)", systemImage: "flame.fill")
                        .foregroundStyle(Fit30Palette.danger)
                    Label("\(snapshot.dailyScore)", systemImage: "star.fill")
                        .foregroundStyle(Fit30Palette.carbs)
                }
                .font(.caption.weight(.semibold).monospacedDigit())
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: Lock screen

    private var circular: some View {
        Gauge(value: snapshot.exerciseProgress) {
            Image(systemName: snapshot.workoutSymbol)
        } currentValueLabel: {
            Text("\(snapshot.dayNumber)")
                .monospacedDigit()
        }
        .gaugeStyle(.accessoryCircular)
        .widgetAccentable()
    }

    private var rectangular: some View {
        VStack(alignment: .leading, spacing: 2) {
            Label("Day \(snapshot.dayNumber) · \(snapshot.workoutFocus)", systemImage: snapshot.workoutSymbol)
                .font(.headline)
                .widgetAccentable()
                .lineLimit(1)
            Text(statusText)
                .font(.caption.monospacedDigit())
                .contentTransition(.numericText())
            Gauge(value: snapshot.exerciseProgress) {
                EmptyView()
            }
            .gaugeStyle(.accessoryLinearCapacity)
        }
    }

    private var inline: some View {
        Label(
            snapshot.workoutCompleted
                ? "Day \(snapshot.dayNumber) \(snapshot.workoutFocus) ✓"
                : "Day \(snapshot.dayNumber) \(snapshot.workoutFocus) \(snapshot.exercisesCompleted)/\(snapshot.exercisesTotal)",
            systemImage: "dumbbell.fill"
        )
    }
}

#Preview {
    WorkoutProgressWidgetView(entry: .placeholder)
        .frame(width: 170, height: 170)
        .background(Fit30Palette.background)
}
