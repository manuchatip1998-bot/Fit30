//
//  SupplementsScreen.swift
//  Fit30
//
//  G6PD rule: a warning is shown EVERY time before supplement information.
//  Unsafe supplements are listed only in a red "Do not take" section and are
//  never presented as recommendations.
//

import SwiftUI

@MainActor
@Observable
final class SupplementsViewModel {
    @ObservationIgnored private let container: AppContainer

    var isWarningPresented = true
    private(set) var hasAcknowledged = false
    private(set) var cancelled = false
    private(set) var lastAcknowledged: Date?
    private(set) var hasG6PD = true

    init(container: AppContainer) {
        self.container = container
    }

    func load() {
        let profile = container.profile
        hasG6PD = profile.hasG6PD
        lastAcknowledged = profile.acknowledgedSupplementWarningAt
    }

    var recommendable: [Supplement] {
        container.g6pdSafety.recommendable(SupplementLibrary.all)
    }

    var safe: [Supplement] { recommendable.filter { $0.g6pdRisk == .safe } }
    var caution: [Supplement] { recommendable.filter { $0.g6pdRisk == .caution } }
    var avoid: [Supplement] { SupplementLibrary.all.filter { $0.g6pdRisk == .avoid } }

    func acknowledge() {
        let profile = container.profile
        profile.acknowledgedSupplementWarningAt = .now
        profile.updatedAt = .now
        container.profileRepository.save()
        lastAcknowledged = profile.acknowledgedSupplementWarningAt
        hasAcknowledged = true
        isWarningPresented = false
        container.haptics.play(.warning)
    }

    func cancel() {
        cancelled = true
        isWarningPresented = false
    }
}

struct SupplementsScreen: View {
    @Environment(AppContainer.self) private var container

    init() {}

    var body: some View {
        SupplementsView(viewModel: SupplementsViewModel(container: container))
    }
}

struct SupplementsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: SupplementsViewModel

    init(viewModel: SupplementsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        Group {
            if viewModel.hasAcknowledged {
                supplementList
            } else {
                ContentUnavailableView {
                    Label("Safety check required", systemImage: "cross.case.fill")
                } description: {
                    Text("Read the G6PD safety warning to view supplement information.")
                } actions: {
                    Button("Show Warning") { viewModel.isWarningPresented = true }
                        .buttonStyle(.borderedProminent)
                }
            }
        }
        .fit30ScreenBackground()
        .navigationTitle("Supplements")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $viewModel.isWarningPresented, onDismiss: {
            if viewModel.cancelled { dismiss() }
        }) {
            G6PDWarningSheet(
                hasG6PD: viewModel.hasG6PD,
                lastAcknowledged: viewModel.lastAcknowledged,
                onAcknowledge: { viewModel.acknowledge() },
                onCancel: { viewModel.cancel() }
            )
            .interactiveDismissDisabled()
        }
        .task { viewModel.load() }
    }

    private var supplementList: some View {
        List {
            Section {
                SafetyBanner(
                    kind: .g6pd,
                    title: "Ask your doctor first",
                    message: "Even 'generally safe' supplements can interact with medicines. Confirm each one with your doctor or pharmacist."
                )
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            }

            Section {
                ForEach(viewModel.safe) { SupplementRow(supplement: $0) }
            } header: {
                Label("Generally considered safe", systemImage: G6PDRisk.safe.symbol)
                    .foregroundStyle(Theme.color(for: .safe))
            } footer: {
                Text("Optional. The meal plan already meets your protein target without supplements.")
            }

            Section {
                ForEach(viewModel.caution) { SupplementRow(supplement: $0) }
            } header: {
                Label("Use with caution — doctor's approval needed", systemImage: G6PDRisk.caution.symbol)
                    .foregroundStyle(Theme.color(for: .caution))
            }

            Section {
                ForEach(viewModel.avoid) { SupplementRow(supplement: $0) }
            } header: {
                Label("Do not take with G6PD", systemImage: G6PDRisk.avoid.symbol)
                    .foregroundStyle(Theme.color(for: .avoid))
            } footer: {
                Text("These are listed so you can recognise and avoid them — they are never recommended by Fit30.")
            }

            Section {
                Text("Fit30 provides general information only and is not a substitute for professional medical advice, diagnosis or treatment. Stop any supplement and seek urgent care if you notice dark urine, yellow skin or eyes, or sudden fatigue.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } header: {
                Text("Disclaimer")
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
    }
}

private struct SupplementRow: View {
    let supplement: Supplement
    @State private var isExpanded = false

    private var tint: Color { Theme.color(for: supplement.g6pdRisk) }

    var body: some View {
        DisclosureGroup(isExpanded: $isExpanded) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                LabeledContent("Typical dose", value: supplement.typicalDose)
                    .font(.footnote)
                Text(supplement.notes)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, 4)
        } label: {
            HStack(spacing: Theme.Spacing.s) {
                Image(systemName: supplement.symbol)
                    .font(.headline)
                    .foregroundStyle(tint)
                    .frame(width: 36, height: 36)
                    .background(tint.opacity(0.15), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(supplement.name)
                        .font(.subheadline.weight(.semibold))
                        .strikethrough(supplement.g6pdRisk == .avoid, color: tint)
                    Text(supplement.purpose)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                    TagChip(text: supplement.g6pdRisk.displayName, symbol: supplement.g6pdRisk.symbol, tint: tint)
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("\(supplement.name), \(supplement.g6pdRisk.displayName)")
    }
}

/// Blocking G6PD warning shown before any supplement information.
struct G6PDWarningSheet: View {
    let hasG6PD: Bool
    let lastAcknowledged: Date?
    let onAcknowledge: () -> Void
    let onCancel: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.l) {
                    HStack(spacing: Theme.Spacing.s) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 40))
                            .foregroundStyle(Fit30Palette.danger)
                            .symbolEffect(.pulse)
                            .accessibilityHidden(true)
                        Text(G6PDSafetyService.warningTitle)
                            .font(.title.bold())
                            .accessibilityAddTraits(.isHeader)
                    }

                    if !hasG6PD {
                        Text("Your profile doesn't list G6PD deficiency, but this check is always shown before supplement information.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }

                    Text(G6PDSafetyService.warningMessage)
                        .font(.body)
                        .fixedSize(horizontal: false, vertical: true)

                    bulletCard(
                        title: "Commonly cited triggers",
                        symbol: "xmark.octagon.fill",
                        tint: Fit30Palette.danger,
                        items: G6PDSafetyService.commonTriggers
                    )

                    bulletCard(
                        title: "Seek medical help if you notice",
                        symbol: "cross.case.fill",
                        tint: Fit30Palette.warning,
                        items: G6PDSafetyService.hemolysisSymptoms
                    )

                    if let lastAcknowledged {
                        Text("Last acknowledged \(lastAcknowledged.formatted(date: .abbreviated, time: .shortened)).")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    VStack(spacing: Theme.Spacing.s) {
                        Button(action: onAcknowledge) {
                            Label("I understand — show supplements", systemImage: "checkmark.shield.fill")
                        }
                        .buttonStyle(PrimaryButtonStyle(tint: Fit30Palette.danger))

                        Button("Cancel", action: onCancel)
                            .buttonStyle(SecondaryButtonStyle(tint: .secondary))
                    }
                }
                .padding(Theme.Spacing.l)
            }
            .fit30ScreenBackground()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: onCancel)
                }
            }
        }
        .presentationDragIndicator(.hidden)
    }

    private func bulletCard(title: String, symbol: String, tint: Color, items: [String]) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Label(title, systemImage: symbol)
                .font(.headline)
                .foregroundStyle(tint)
            ForEach(items, id: \.self) { item in
                HStack(alignment: .top, spacing: Theme.Spacing.xs) {
                    Text("•").foregroundStyle(tint)
                    Text(item)
                        .font(.subheadline)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(padding: Theme.Spacing.m, cornerRadius: Theme.Radius.medium, tint: tint)
        .accessibilityElement(children: .combine)
    }
}

#Preview("Supplements") {
    NavigationStack {
        SupplementsScreen()
    }
    .environment(AppContainer.preview())
    .preferredColorScheme(.dark)
}
