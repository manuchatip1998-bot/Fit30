//
//  ProgressInsightSections.swift
//  Fit30
//
//  Smart recommendations and the monthly comparison table.
//

import SwiftUI

struct ProgressRecommendationsSection: View {
    let viewModel: ProgressViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            SectionHeader(
                title: "Smart Recommendations",
                subtitle: viewModel.calorieAdjustment == 0
                    ? "Daily target \(viewModel.calorieTarget.formatted()) kcal"
                    : "Daily target \(viewModel.calorieTarget.formatted()) kcal (\(Self.signed(viewModel.calorieAdjustment)) kcal applied)"
            )
            ForEach(viewModel.recommendations) { recommendation in
                ProgressRecommendationCard(
                    recommendation: recommendation,
                    isApplied: viewModel.isApplied(recommendation),
                    onApply: { viewModel.apply(recommendation) }
                )
            }
        }
    }

    static func signed(_ value: Int) -> String {
        value > 0 ? "+\(value)" : (value < 0 ? "−\(abs(value))" : "0")
    }
}

struct ProgressRecommendationCard: View {
    let recommendation: Recommendation
    let isApplied: Bool
    let onApply: () -> Void

    private var tint: Color {
        switch recommendation.kind {
        case .plateau: Fit30Palette.warning
        case .increaseWeight: Theme.accent
        case .protein: Fit30Palette.protein
        case .hydration: Fit30Palette.water
        case .sleep: Fit30Palette.sleep
        case .steps: Fit30Palette.steps
        case .kneeCare: Fit30Palette.danger
        case .recovery: Fit30Palette.water
        case .onTrack: Fit30Palette.success
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            HStack(alignment: .top, spacing: Theme.Spacing.s) {
                Image(systemName: recommendation.symbol)
                    .font(.title3)
                    .foregroundStyle(tint)
                    .frame(width: 36, height: 36)
                    .background(tint.opacity(0.16), in: Circle())
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text(recommendation.title)
                        .font(.headline)
                    Text(recommendation.message)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            if !recommendation.bulletPoints.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(recommendation.bulletPoints, id: \.self) { point in
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.caption)
                                .foregroundStyle(tint)
                            Text(point)
                                .font(.footnote)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }

            if let adjustment = recommendation.calorieAdjustment {
                if isApplied {
                    Label("Applied — new daily target saved", systemImage: "checkmark.seal.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Fit30Palette.success)
                } else {
                    Button(action: onApply) {
                        Label("Apply \(ProgressRecommendationsSection.signed(adjustment)) kcal", systemImage: "slider.horizontal.3")
                    }
                    .buttonStyle(SecondaryButtonStyle(tint: tint))
                    .accessibilityHint("Changes your daily calorie target by \(adjustment) kilocalories")
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(tint: tint)
        .accessibilityElement(children: .contain)
    }
}

struct ProgressMonthlyComparisonCard: View {
    let viewModel: ProgressViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            SectionHeader(title: "Monthly Comparison", subtitle: "\(viewModel.thisMonthName) vs \(viewModel.lastMonthName)")

            Grid(alignment: .leading, horizontalSpacing: Theme.Spacing.s, verticalSpacing: Theme.Spacing.s) {
                GridRow {
                    Text("")
                    Text(viewModel.lastMonthName)
                        .gridColumnAlignment(.trailing)
                    Text(viewModel.thisMonthName)
                        .gridColumnAlignment(.trailing)
                    Text("Change")
                        .gridColumnAlignment(.trailing)
                }
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)

                ForEach(viewModel.monthlyRows) { row in
                    Divider()
                        .gridCellUnsizedAxes(.horizontal)
                    GridRow {
                        Label(row.title, systemImage: row.symbol)
                            .font(.subheadline)
                            .labelStyle(ProgressCompactLabelStyle())
                        Text(row.text(row.lastMonth) + (row.lastMonth == nil || row.unit.isEmpty ? "" : " \(row.unit)"))
                            .font(.subheadline.monospacedDigit())
                            .foregroundStyle(.secondary)
                        Text(row.text(row.thisMonth) + (row.thisMonth == nil || row.unit.isEmpty ? "" : " \(row.unit)"))
                            .font(.subheadline.weight(.semibold).monospacedDigit())
                        Text(row.deltaText)
                            .font(.subheadline.weight(.bold).monospacedDigit())
                            .foregroundStyle(deltaColor(row))
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(accessibilityText(row))
                }
            }
        }
        .glassCard()
    }

    private func deltaColor(_ row: ProgressMonthlyRow) -> Color {
        switch row.isImprovement {
        case .some(true): Fit30Palette.success
        case .some(false): Fit30Palette.danger
        case .none: .secondary
        }
    }

    private func accessibilityText(_ row: ProgressMonthlyRow) -> String {
        "\(row.title): \(viewModel.lastMonthName) \(row.text(row.lastMonth)) \(row.unit), \(viewModel.thisMonthName) \(row.text(row.thisMonth)) \(row.unit), change \(row.deltaText)"
    }
}

/// Icon + title with a fixed-width icon column.
struct ProgressCompactLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 6) {
            configuration.icon
                .foregroundStyle(Theme.accent)
                .frame(width: 18)
            configuration.title
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
    }
}

#Preview("Insights") {
    let container = AppContainer.preview()
    let viewModel = ProgressViewModel(container: container)
    viewModel.load()
    return ScrollView {
        VStack(spacing: 16) {
            ProgressRecommendationsSection(viewModel: viewModel)
            ProgressMonthlyComparisonCard(viewModel: viewModel)
        }
        .padding()
    }
    .fit30ScreenBackground()
    .environment(container)
    .preferredColorScheme(.dark)
}
