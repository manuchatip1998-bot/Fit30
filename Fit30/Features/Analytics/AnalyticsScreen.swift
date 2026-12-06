//
//  AnalyticsScreen.swift
//  Fit30
//
//  Charts: weight, waist, protein, calories, workout volume, strength,
//  water and sleep — over 7, 30 or 90 days.
//

import Charts
import SwiftUI

struct AnalyticsScreen: View {
    @Environment(AppContainer.self) private var container

    var body: some View {
        AnalyticsDashboardView(viewModel: AnalyticsViewModel(container: container))
    }
}

struct AnalyticsDashboardView: View {
    @Environment(AppContainer.self) private var container
    @State private var viewModel: AnalyticsViewModel

    init(viewModel: AnalyticsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.l) {
                rangePicker
                summaryTiles
                weightChart
                waistChart
                proteinChart
                caloriesChart
                volumeChart
                strengthChart
                waterChart
                sleepChart
            }
            .padding(.horizontal, Theme.Spacing.m)
            .padding(.bottom, Theme.Spacing.xxl)
            .animation(Theme.Motion.spring, value: viewModel.range)
        }
        .fit30ScreenBackground()
        .navigationTitle("Analytics")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.selection, trigger: viewModel.range)
        .task { viewModel.load() }
        .onChange(of: viewModel.range) { viewModel.load() }
        .onChange(of: container.dataVersion) { viewModel.load() }
    }

    // MARK: Header

    private var rangePicker: some View {
        @Bindable var viewModel = viewModel
        return Picker("Range", selection: $viewModel.range) {
            ForEach(AnalyticsRange.allCases) { range in
                Text(range.title)
                    .tag(range)
                    .accessibilityLabel(range.accessibilityName)
            }
        }
        .pickerStyle(.segmented)
    }

    private var summaryTiles: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: Theme.Spacing.s), GridItem(.flexible(), spacing: Theme.Spacing.s)], spacing: Theme.Spacing.s) {
            StatTile(
                title: "Avg Protein",
                value: viewModel.averageProtein.map { "\(Int($0.rounded()))" } ?? "—",
                unit: "g",
                symbol: "fork.knife",
                tint: Fit30Palette.protein,
                caption: "Target \(Int(viewModel.proteinTarget)) g"
            )
            StatTile(
                title: "Avg Calories",
                value: viewModel.averageCalories.map { Int($0.rounded()).formatted() } ?? "—",
                unit: "kcal",
                symbol: "flame.fill",
                tint: Fit30Palette.calories,
                caption: "Target \(Int(viewModel.calorieTarget).formatted()) kcal"
            )
            StatTile(
                title: "Workouts",
                value: "\(viewModel.workoutsCompleted)",
                symbol: "dumbbell.fill",
                tint: Theme.accent,
                caption: "Last \(viewModel.range.rawValue) days"
            )
            StatTile(
                title: "Total Volume",
                value: viewModel.totalVolume >= 1000
                    ? (viewModel.totalVolume / 1000).formatted(decimals: 1)
                    : Int(viewModel.totalVolume).formatted(),
                unit: viewModel.totalVolume >= 1000 ? "t" : "kg",
                symbol: "scalemass.fill",
                tint: Fit30Palette.fat,
                caption: "Reps × kg lifted"
            )
        }
    }

    // MARK: Body charts

    private var weightChart: some View {
        AnalyticsChartCard(
            title: "Weight Trend",
            subtitle: viewModel.weightChange.map { "\(AnalyticsViewModel.signed($0)) kg" },
            symbol: "scalemass.fill",
            tint: Theme.accent,
            isEmpty: viewModel.weight.count < 2,
            emptyMessage: "Log your weight at least twice in this range."
        ) {
            Chart(viewModel.weight) { point in
                LineMark(x: .value("Date", point.date), y: .value("Weight", point.value))
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(Theme.accent)
                    .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round))
                PointMark(x: .value("Date", point.date), y: .value("Weight", point.value))
                    .foregroundStyle(Theme.accent)
                    .symbolSize(24)
            }
            .chartYScale(domain: viewModel.domain(for: viewModel.weight))
            .fit30AnalyticsDateAxis()
            .accessibilityLabel("Weight trend")
            .accessibilityValue(viewModel.weightChange.map { "Changed \(AnalyticsViewModel.signed($0)) kilograms" } ?? "")
        }
    }

    private var waistChart: some View {
        AnalyticsChartCard(
            title: "Waist Trend",
            subtitle: "Goal \(viewModel.goalWaist.formatted(decimals: 0)) cm",
            symbol: "ruler.fill",
            tint: Fit30Palette.steps,
            isEmpty: viewModel.waist.count < 2,
            emptyMessage: "Measure your waist weekly to see the trend."
        ) {
            Chart {
                ForEach(viewModel.waist) { point in
                    LineMark(x: .value("Date", point.date), y: .value("Waist", point.value))
                        .interpolationMethod(.catmullRom)
                        .foregroundStyle(Fit30Palette.steps)
                        .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round))
                    PointMark(x: .value("Date", point.date), y: .value("Waist", point.value))
                        .foregroundStyle(Fit30Palette.steps)
                        .symbolSize(24)
                }
            }
            .chartYScale(domain: viewModel.domain(for: viewModel.waist))
            .fit30AnalyticsDateAxis()
            .accessibilityLabel("Waist trend")
            .accessibilityValue(viewModel.waistChange.map { "Changed \(AnalyticsViewModel.signed($0)) centimetres" } ?? "")
        }
    }

    // MARK: Nutrition charts

    private var proteinChart: some View {
        AnalyticsChartCard(
            title: "Protein Intake",
            subtitle: viewModel.averageProtein.map { "avg \(Int($0.rounded())) g" },
            symbol: "fork.knife",
            tint: Fit30Palette.protein,
            isEmpty: viewModel.protein.isEmpty,
            emptyMessage: "Mark meals as eaten to track protein."
        ) {
            Chart {
                ForEach(viewModel.protein) { point in
                    BarMark(x: .value("Day", point.date, unit: .day), y: .value("Protein", point.value))
                        .foregroundStyle(point.value >= viewModel.proteinTarget * 0.9 ? Fit30Palette.success : Fit30Palette.protein)
                        .cornerRadius(4)
                }
                targetRule(viewModel.proteinTarget, label: "\(Int(viewModel.proteinTarget)) g")
            }
            .fit30AnalyticsDateAxis()
            .accessibilityLabel("Protein per day")
            .accessibilityValue(viewModel.averageProtein.map { "Average \(Int($0)) grams, target \(Int(viewModel.proteinTarget))" } ?? "")
        }
    }

    private var caloriesChart: some View {
        AnalyticsChartCard(
            title: "Calories",
            subtitle: viewModel.averageCalories.map { "avg \(Int($0.rounded()).formatted()) kcal" },
            symbol: "flame.fill",
            tint: Fit30Palette.calories,
            isEmpty: viewModel.calories.isEmpty,
            emptyMessage: "Mark meals as eaten to track calories."
        ) {
            Chart {
                ForEach(viewModel.calories) { point in
                    BarMark(x: .value("Day", point.date, unit: .day), y: .value("Calories", point.value))
                        .foregroundStyle(abs(point.value - viewModel.calorieTarget) <= viewModel.calorieTarget * 0.1 ? Fit30Palette.calories : Fit30Palette.warning)
                        .cornerRadius(4)
                }
                targetRule(viewModel.calorieTarget, label: "\(Int(viewModel.calorieTarget).formatted()) kcal")
            }
            .fit30AnalyticsDateAxis()
            .accessibilityLabel("Calories per day")
            .accessibilityValue(viewModel.averageCalories.map { "Average \(Int($0)) kilocalories, target \(Int(viewModel.calorieTarget))" } ?? "")
        }
    }

    // MARK: Training charts

    private var volumeChart: some View {
        AnalyticsChartCard(
            title: "Workout Volume",
            subtitle: "kg per session",
            symbol: "chart.bar.fill",
            tint: Fit30Palette.fat,
            isEmpty: viewModel.volume.isEmpty,
            emptyMessage: "Complete a strength workout to see volume."
        ) {
            Chart(viewModel.volume) { point in
                BarMark(x: .value("Day", point.date, unit: .day), y: .value("Volume", point.value))
                    .foregroundStyle(
                        LinearGradient(colors: [Fit30Palette.fat.opacity(0.6), Fit30Palette.fat], startPoint: .bottom, endPoint: .top)
                    )
                    .cornerRadius(4)
            }
            .fit30AnalyticsDateAxis()
            .accessibilityLabel("Workout volume per session")
            .accessibilityValue("Total \(Int(viewModel.totalVolume)) kilograms")
        }
    }

    private var strengthChart: some View {
        AnalyticsChartCard(
            title: "Strength Progress",
            subtitle: "Top set weight",
            symbol: "dumbbell.fill",
            tint: Theme.accent,
            isEmpty: viewModel.strength.isEmpty,
            emptyMessage: "Log dumbbell weights during workouts to see your strength progress."
        ) {
            VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                Chart(viewModel.strength) { point in
                    LineMark(x: .value("Date", point.date), y: .value("Weight", point.kg))
                        .foregroundStyle(by: .value("Exercise", point.exerciseName))
                        .symbol(by: .value("Exercise", point.exerciseName))
                        .interpolationMethod(.monotone)
                }
                .chartForegroundStyleScale(range: [
                    Fit30Palette.orange, Fit30Palette.water, Fit30Palette.steps, Fit30Palette.fat, Fit30Palette.carbs
                ])
                .chartLegend(position: .bottom, alignment: .leading)
                .fit30AnalyticsDateAxis()
                .accessibilityLabel("Strength progress")

                if !viewModel.strengthGains.isEmpty {
                    ForEach(viewModel.strengthGains, id: \.name) { item in
                        HStack {
                            Text(item.name)
                                .font(.caption)
                                .lineLimit(1)
                            Spacer()
                            Text("\(AnalyticsViewModel.signed(item.gain)) kg")
                                .font(.caption.weight(.bold).monospacedDigit())
                                .foregroundStyle(item.gain > 0 ? Fit30Palette.success : .secondary)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
            }
        }
        .frame(minHeight: 0)
    }

    // MARK: Recovery charts

    private var waterChart: some View {
        AnalyticsChartCard(
            title: "Water",
            subtitle: viewModel.averageWater.map { "avg \($0.formatted(decimals: 1)) L" },
            symbol: "drop.fill",
            tint: Fit30Palette.water,
            isEmpty: viewModel.water.isEmpty,
            emptyMessage: "Log water to see your hydration history."
        ) {
            Chart {
                ForEach(viewModel.water) { point in
                    BarMark(x: .value("Day", point.date, unit: .day), y: .value("Litres", point.value))
                        .foregroundStyle(point.value >= viewModel.waterGoalLiters ? Fit30Palette.water : Fit30Palette.water.opacity(0.45))
                        .cornerRadius(4)
                }
                targetRule(viewModel.waterGoalLiters, label: "\(viewModel.waterGoalLiters.formatted(decimals: 2)) L")
            }
            .fit30AnalyticsDateAxis()
            .accessibilityLabel("Water per day")
            .accessibilityValue(viewModel.averageWater.map { "Average \($0.formatted(decimals: 1)) litres" } ?? "")
        }
    }

    private var sleepChart: some View {
        AnalyticsChartCard(
            title: "Sleep",
            subtitle: viewModel.averageSleep.map { "avg \($0.formatted(decimals: 1)) h" },
            symbol: "moon.zzz.fill",
            tint: Fit30Palette.sleep,
            isEmpty: viewModel.sleep.isEmpty,
            emptyMessage: "Log sleep to see your recovery trend."
        ) {
            Chart {
                ForEach(viewModel.sleep) { point in
                    BarMark(x: .value("Day", point.date, unit: .day), y: .value("Hours", point.value))
                        .foregroundStyle(point.value >= viewModel.sleepGoalHours - 0.25 ? Fit30Palette.sleep : Fit30Palette.sleep.opacity(0.45))
                        .cornerRadius(4)
                }
                targetRule(viewModel.sleepGoalHours, label: "\(viewModel.sleepGoalHours.formatted(decimals: 2)) h")
            }
            .fit30AnalyticsDateAxis()
            .accessibilityLabel("Sleep hours per night")
            .accessibilityValue(viewModel.averageSleep.map { "Average \($0.formatted(decimals: 1)) hours" } ?? "")
        }
    }

    // MARK: Helpers

    private func targetRule(_ value: Double, label: String) -> some ChartContent {
        RuleMark(y: .value("Target", value))
            .foregroundStyle(.white.opacity(0.7))
            .lineStyle(StrokeStyle(lineWidth: 1, dash: [5, 4]))
            .annotation(position: .top, alignment: .trailing) {
                Text(label)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
    }
}

/// Glass card wrapping a chart, with an empty state.
struct AnalyticsChartCard<Content: View>: View {
    let title: String
    let subtitle: String?
    let symbol: String
    let tint: Color
    let isEmpty: Bool
    let emptyMessage: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            HStack(spacing: Theme.Spacing.xs) {
                Image(systemName: symbol)
                    .foregroundStyle(tint)
                Text(title)
                    .font(.headline)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                if let subtitle {
                    Text(subtitle)
                        .font(.caption.weight(.semibold).monospacedDigit())
                        .foregroundStyle(.secondary)
                }
            }

            if isEmpty {
                ContentUnavailableView {
                    Label("No data yet", systemImage: symbol)
                } description: {
                    Text(emptyMessage)
                }
                .frame(minHeight: 160)
            } else {
                content()
                    .frame(minHeight: 200)
            }
        }
        .glassCard()
    }
}

extension View {
    /// Day-month date labels for analytics charts.
    func fit30AnalyticsDateAxis() -> some View {
        chartXAxis {
            AxisMarks(values: .automatic(desiredCount: 4)) { _ in
                AxisGridLine()
                AxisValueLabel(format: .dateTime.day().month(.abbreviated))
            }
        }
    }
}

#Preview("Analytics") {
    NavigationStack {
        AnalyticsScreen()
    }
    .environment(AppContainer.preview())
    .preferredColorScheme(.dark)
}
