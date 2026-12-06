//
//  ProgressScreen.swift
//  Fit30
//
//  Progress tab: weight goal, body composition, measurements, weight chart,
//  smart recommendations, monthly comparison and weekly photos.
//

import Charts
import SwiftUI

struct ProgressScreen: View {
    @Environment(AppContainer.self) private var container

    var body: some View {
        ProgressDashboardView(viewModel: ProgressViewModel(container: container))
    }
}

struct ProgressDashboardView: View {
    @Environment(AppContainer.self) private var container
    @State private var viewModel: ProgressViewModel
    @State private var showMeasurementEntry = false

    init(viewModel: ProgressViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.l) {
                    weightGoalCard
                    bodyCompositionRow
                    waistCard
                    weightChartCard
                    measurementGrid
                    logButton
                    insightLinks
                    ProgressRecommendationsSection(viewModel: viewModel)
                    ProgressMonthlyComparisonCard(viewModel: viewModel)
                    ProgressPhotosSection(viewModel: viewModel)
                }
                .padding(.horizontal, Theme.Spacing.m)
                .padding(.bottom, Theme.Spacing.xxl)
            }
            .fit30ScreenBackground()
            .navigationTitle("Progress")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showMeasurementEntry = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                    .accessibilityLabel("Log measurement")
                }
            }
            .sheet(isPresented: $showMeasurementEntry) {
                MeasurementEntrySheet()
            }
            .task { viewModel.load() }
            .onChange(of: container.dataVersion) { viewModel.load() }
            .alert(
                "Photo",
                isPresented: Binding(
                    get: { viewModel.errorMessage != nil },
                    set: { if !$0 { viewModel.errorMessage = nil } }
                )
            ) {
                Button("OK", role: .cancel) { viewModel.errorMessage = nil }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }

    // MARK: Weight goal

    private var weightGoalCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.m) {
            HStack {
                Label("Weight Goal", systemImage: "scalemass.fill")
                    .font(.headline)
                Spacer()
                TagChip(text: "\(Int((viewModel.weightProgress * 100).rounded()))%", symbol: "target")
            }

            HStack(alignment: .bottom) {
                weightColumn(title: "Start", value: viewModel.startWeight, alignment: .leading)
                Spacer()
                VStack(spacing: 2) {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(viewModel.currentWeight.formatted(decimals: 1))
                            .font(.system(.largeTitle, design: .rounded).weight(.bold).monospacedDigit())
                            .contentTransition(.numericText())
                        Text("kg")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                    }
                    Text("Current")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                weightColumn(title: "Goal", value: viewModel.goalWeight, alignment: .trailing)
            }

            ProgressBar(progress: viewModel.weightProgress, tint: Theme.accent, height: 10)

            HStack {
                Label("\(viewModel.kgLost.formatted(decimals: 1)) kg lost", systemImage: "arrow.down.circle.fill")
                    .foregroundStyle(Fit30Palette.success)
                Spacer()
                Label("\(viewModel.kgToGo.formatted(decimals: 1)) kg to go", systemImage: "flag.checkered")
                    .foregroundStyle(.secondary)
            }
            .font(.subheadline.weight(.semibold))
        }
        .glassCard(tint: Theme.accent)
        .accessibilityElement(children: .combine)
    }

    private func weightColumn(title: String, value: Double, alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 2) {
            Text("\(value.formatted(decimals: 1)) kg")
                .font(.headline.monospacedDigit())
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: Body composition

    private var bodyCompositionRow: some View {
        HStack(spacing: Theme.Spacing.s) {
            StatTile(
                title: "BMI",
                value: viewModel.bmi.formatted(decimals: 1),
                symbol: "figure.stand",
                tint: Fit30Palette.water,
                caption: viewModel.bmiCategory
            )
            StatTile(
                title: "Body Fat",
                value: viewModel.bodyFat.map { $0.formatted(decimals: 1) } ?? "—",
                unit: viewModel.bodyFat == nil ? nil : "%",
                symbol: "percent",
                tint: Fit30Palette.fat,
                caption: viewModel.bodyFat == nil ? "Log waist + neck" : nil
            )
        }
    }

    private var waistCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            HStack {
                Label("Waist vs Goal", systemImage: "ruler.fill")
                    .font(.headline)
                Spacer()
                Text("\(viewModel.currentWaist.formatted(decimals: 1)) → \(viewModel.goalWaist.formatted(decimals: 0)) cm")
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            ProgressBar(progress: viewModel.waistProgress, tint: Fit30Palette.steps, height: 10)
            Text(viewModel.waistToGo > 0
                 ? "\(viewModel.waistToGo.formatted(decimals: 1)) cm to your \(viewModel.goalWaist.formatted(decimals: 0)) cm goal"
                 : "Waist goal reached — amazing work!")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .glassCard()
        .accessibilityElement(children: .combine)
    }

    // MARK: Weight chart

    private var weightChartCard: some View {
        @Bindable var viewModel = viewModel
        return VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            HStack {
                Text("Weight Trend")
                    .font(.headline)
                Spacer()
                Button {
                    withAnimation(Theme.Motion.spring) { viewModel.showGoalOnChart.toggle() }
                } label: {
                    Label("Goal", systemImage: viewModel.showGoalOnChart ? "flag.fill" : "flag")
                }
                .buttonStyle(PillButtonStyle(tint: Fit30Palette.success, isSelected: viewModel.showGoalOnChart))
                .accessibilityLabel(viewModel.showGoalOnChart ? "Hide goal line" : "Show goal line")
            }

            Picker("Range", selection: $viewModel.chartRange) {
                ForEach(ProgressChartRange.allCases) { range in
                    Text(range.rawValue)
                        .tag(range)
                        .accessibilityLabel(range.accessibilityName)
                }
            }
            .pickerStyle(.segmented)

            if viewModel.weightPoints.count < 2 {
                ContentUnavailableView(
                    "Not enough data",
                    systemImage: "chart.xyaxis.line",
                    description: Text("Log your weight at least twice to see a trend.")
                )
                .frame(height: 200)
            } else {
                Chart {
                    ForEach(viewModel.weightPoints, id: \.date) { point in
                        LineMark(x: .value("Date", point.date), y: .value("Weight", point.kg))
                            .interpolationMethod(.catmullRom)
                            .foregroundStyle(Theme.accent)
                            .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round))
                        PointMark(x: .value("Date", point.date), y: .value("Weight", point.kg))
                            .foregroundStyle(Theme.accent)
                            .symbolSize(28)
                    }
                    if viewModel.showGoalOnChart {
                        RuleMark(y: .value("Goal", viewModel.goalWeight))
                            .foregroundStyle(Fit30Palette.success)
                            .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
                            .annotation(position: .top, alignment: .leading) {
                                Text("Goal \(viewModel.goalWeight.formatted(decimals: 0)) kg")
                                    .font(.caption2.bold())
                                    .foregroundStyle(Fit30Palette.success)
                            }
                    }
                }
                .chartYScale(domain: viewModel.weightDomain)
                .chartXAxis {
                    AxisMarks(values: .automatic(desiredCount: 4)) { _ in
                        AxisGridLine()
                        AxisValueLabel(format: .dateTime.day().month(.abbreviated))
                    }
                }
                .frame(height: 220)
                .animation(Theme.Motion.spring, value: viewModel.chartRange)
                .accessibilityLabel("Weight trend chart")
                .accessibilityValue(viewModel.weightTrendSummary)
            }
        }
        .glassCard()
    }

    // MARK: Measurements

    private var measurementGrid: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            SectionHeader(title: "Body Measurements", subtitle: "Change since your first entry")
            LazyVGrid(columns: [GridItem(.flexible(), spacing: Theme.Spacing.s), GridItem(.flexible(), spacing: Theme.Spacing.s)], spacing: Theme.Spacing.s) {
                ForEach(viewModel.metricSummaries) { summary in
                    ProgressMetricTile(summary: summary)
                }
            }
        }
    }

    private var logButton: some View {
        Button {
            showMeasurementEntry = true
        } label: {
            Label("Log Measurement", systemImage: "ruler.fill")
        }
        .buttonStyle(.fit30Primary)
    }

    private var insightLinks: some View {
        HStack(spacing: Theme.Spacing.s) {
            NavigationLink {
                CalendarScreen()
            } label: {
                insightLinkLabel(title: "Calendar", subtitle: "Daily completion", symbol: "calendar", tint: Fit30Palette.water)
            }
            NavigationLink {
                AnalyticsScreen()
            } label: {
                insightLinkLabel(title: "Analytics", subtitle: "Trends & strength", symbol: "chart.bar.xaxis", tint: Fit30Palette.fat)
            }
        }
        .buttonStyle(.plain)
    }

    private func insightLinkLabel(title: String, subtitle: String, symbol: String, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            HStack {
                Image(systemName: symbol)
                    .font(.title3)
                    .foregroundStyle(tint)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.bold())
                    .foregroundStyle(.tertiary)
            }
            Text(title)
                .font(.headline)
            Text(subtitle)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(padding: Theme.Spacing.s, cornerRadius: Theme.Radius.medium, tint: tint)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens \(title)")
    }
}

/// Latest value + change since start for one body metric.
struct ProgressMetricTile: View {
    let summary: ProgressMetricSummary

    private var tint: Color {
        switch summary.isImprovement {
        case .some(true): Fit30Palette.success
        case .some(false): Fit30Palette.danger
        case .none: .secondary
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: summary.metric.symbol)
                    .foregroundStyle(Theme.accent)
                    .frame(width: 18)
                Text(summary.metric.displayName)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer(minLength: 0)
            }
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(summary.latest.map { $0.formatted(decimals: 1) } ?? "—")
                    .font(.title3.bold().monospacedDigit())
                    .contentTransition(.numericText())
                if summary.latest != nil {
                    Text(summary.metric.unit)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            if let change = summary.change {
                HStack(spacing: 3) {
                    Image(systemName: change < -0.049 ? "arrow.down.right" : (change > 0.049 ? "arrow.up.right" : "equal"))
                    Text("\(change > 0.049 ? "+" : (change < -0.049 ? "−" : ""))\(abs(change).formatted(decimals: 1)) \(summary.metric.unit)")
                        .monospacedDigit()
                }
                .font(.caption.weight(.semibold))
                .foregroundStyle(tint)
            } else {
                Text("No data yet")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(padding: Theme.Spacing.s, cornerRadius: Theme.Radius.medium)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    private var accessibilityText: String {
        guard let latest = summary.latest else { return "\(summary.metric.displayName): no data yet" }
        var text = "\(summary.metric.displayName): \(latest.formatted(decimals: 1)) \(summary.metric.unit)"
        if let change = summary.change {
            let direction = change < 0 ? "down" : "up"
            text += ", \(direction) \(abs(change).formatted(decimals: 1)) since start"
            if let improvement = summary.isImprovement {
                text += improvement ? ", improving" : ", moving the wrong way"
            }
        }
        return text
    }
}

#Preview("Progress") {
    ProgressScreen()
        .environment(AppContainer.preview())
        .preferredColorScheme(.dark)
}
