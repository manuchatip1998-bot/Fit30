//
//  ShoppingListScreen.swift
//  Fit30
//
//  Aggregated, checkable shopping list for a range of plan days
//  (swapped meals included). Checked items persist per range.
//

import SwiftUI

@MainActor
@Observable
final class ShoppingListViewModel {
    enum Scope: String, CaseIterable, Identifiable {
        case requested, today, week

        var id: String { rawValue }
    }

    @ObservationIgnored private let container: AppContainer
    @ObservationIgnored private let defaults: UserDefaults
    let requestedRange: ClosedRange<Int>

    var scope: Scope = .requested
    private(set) var sections: [ShoppingSection] = []
    private(set) var checked: Set<String> = []
    private(set) var mealCount = 0
    private(set) var todayDay = 1

    init(container: AppContainer, dayRange: ClosedRange<Int>, defaults: UserDefaults = .standard) {
        self.container = container
        self.defaults = defaults
        let lower = min(max(dayRange.lowerBound, 1), WorkoutProgramService.totalDays)
        let upper = min(max(dayRange.upperBound, lower), WorkoutProgramService.totalDays)
        self.requestedRange = lower...upper
    }

    var activeRange: ClosedRange<Int> {
        switch scope {
        case .requested:
            return requestedRange
        case .today:
            return todayDay...todayDay
        case .week:
            let start = ((todayDay - 1) / 7) * 7 + 1
            return start...min(start + 6, WorkoutProgramService.totalDays)
        }
    }

    func title(for scope: Scope) -> String {
        switch scope {
        case .requested:
            requestedRange.count == 1 ? "Day \(requestedRange.lowerBound)" : "Days \(requestedRange.lowerBound)–\(requestedRange.upperBound)"
        case .today: "Today"
        case .week: "This Week"
        }
    }

    var rangeTitle: String {
        let range = activeRange
        return range.count == 1 ? "Day \(range.lowerBound)" : "Days \(range.lowerBound)–\(range.upperBound)"
    }

    var totalItems: Int { sections.reduce(0) { $0 + $1.items.count } }

    var checkedCount: Int {
        sections.reduce(0) { total, section in total + section.items.filter { checked.contains($0.id) }.count }
    }

    var progress: Double { totalItems == 0 ? 0 : Double(checkedCount) / Double(totalItems) }

    private var storageKey: String { "fit30.shopping.checked.\(activeRange.lowerBound)-\(activeRange.upperBound)" }

    func load() {
        todayDay = container.todayDayNumber
        reload()
    }

    func reload() {
        let plans = activeRange.compactMap { container.mealPlan(forDay: $0) }
        mealCount = plans.reduce(0) { $0 + $1.meals.count }
        sections = ShoppingListBuilder.build(from: plans)
        checked = Set(defaults.stringArray(forKey: storageKey) ?? [])
    }

    func toggle(_ item: ShoppingItem) {
        if checked.contains(item.id) {
            checked.remove(item.id)
        } else {
            checked.insert(item.id)
        }
        persist()
    }

    func clearChecks() {
        checked = []
        persist()
    }

    private func persist() {
        defaults.set(Array(checked).sorted(), forKey: storageKey)
    }

    var shareText: String {
        var lines = ["Fit30 Shopping List — \(rangeTitle) (\(mealCount) meals)", ""]
        for section in sections {
            lines.append(section.category.displayName.uppercased())
            for item in section.items {
                lines.append("\(checked.contains(item.id) ? "☑︎" : "☐") \(item.name) — \(item.displayQuantity)")
            }
            lines.append("")
        }
        lines.append("All recipes are G6PD-safe (no fava beans).")
        return lines.joined(separator: "\n")
    }
}

struct ShoppingListScreen: View {
    let dayRange: ClosedRange<Int>
    @Environment(AppContainer.self) private var container

    init(dayRange: ClosedRange<Int>) {
        self.dayRange = dayRange
    }

    var body: some View {
        ShoppingListView(viewModel: ShoppingListViewModel(container: container, dayRange: dayRange))
    }
}

struct ShoppingListView: View {
    @Environment(AppContainer.self) private var container
    @State private var viewModel: ShoppingListViewModel
    @State private var confirmClear = false

    init(viewModel: ShoppingListViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                    Picker("Range", selection: $viewModel.scope) {
                        ForEach(ShoppingListViewModel.Scope.allCases) { scope in
                            Text(viewModel.title(for: scope)).tag(scope)
                        }
                    }
                    .pickerStyle(.segmented)

                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(viewModel.rangeTitle)
                                .font(.headline)
                            Text("\(viewModel.mealCount) meals · \(viewModel.totalItems) items")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text("\(viewModel.checkedCount)/\(viewModel.totalItems)")
                            .font(.title3.bold().monospacedDigit())
                            .foregroundStyle(Fit30Palette.steps)
                            .contentTransition(.numericText())
                    }
                    ProgressBar(progress: viewModel.progress, tint: Fit30Palette.steps)
                }
                .padding(.vertical, 4)
                .accessibilityElement(children: .contain)
            }

            if viewModel.sections.isEmpty {
                ContentUnavailableView("Nothing to buy", systemImage: "cart", description: Text("No meals planned in this range."))
            }

            ForEach(viewModel.sections) { section in
                Section {
                    ForEach(section.items) { item in
                        let isChecked = viewModel.checked.contains(item.id)
                        Button {
                            withAnimation(Theme.Motion.quick) { viewModel.toggle(item) }
                        } label: {
                            HStack(spacing: Theme.Spacing.s) {
                                Image(systemName: isChecked ? "checkmark.circle.fill" : "circle")
                                    .font(.title3)
                                    .foregroundStyle(isChecked ? Fit30Palette.success : .secondary)
                                    .contentTransition(.symbolEffect(.replace))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.name)
                                        .font(.subheadline)
                                        .foregroundStyle(isChecked ? .secondary : .primary)
                                        .strikethrough(isChecked, color: .secondary)
                                    if item.usedInMeals > 1 {
                                        Text("Used in \(item.usedInMeals) meals")
                                            .font(.caption2)
                                            .foregroundStyle(.tertiary)
                                    }
                                }
                                Spacer()
                                Text(item.displayQuantity)
                                    .font(.subheadline.monospacedDigit())
                                    .foregroundStyle(.secondary)
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("\(item.name), \(item.displayQuantity)")
                        .accessibilityValue(isChecked ? "In cart" : "Not in cart")
                        .accessibilityAddTraits(.isButton)
                    }
                } header: {
                    Label(section.category.displayName, systemImage: section.category.symbol)
                        .foregroundStyle(Theme.accent)
                }
            }

            Section {
                Text("Quantities are summed across every meal in the range, including meals you swapped. All items are G6PD-safe — no fava (broad) beans.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .listStyle(.insetGrouped)
        .fit30ScreenBackground()
        .navigationTitle("Shopping List")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ShareLink(item: viewModel.shareText) {
                    Image(systemName: "square.and.arrow.up")
                }
                .accessibilityLabel("Share shopping list")
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    confirmClear = true
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                }
                .disabled(viewModel.checkedCount == 0)
                .accessibilityLabel("Clear all checks")
            }
        }
        .confirmationDialog("Clear all checked items?", isPresented: $confirmClear, titleVisibility: .visible) {
            Button("Clear Checks", role: .destructive) { viewModel.clearChecks() }
        }
        .sensoryFeedback(.selection, trigger: viewModel.checkedCount)
        .onChange(of: viewModel.scope) { _, _ in viewModel.reload() }
        .task { viewModel.load() }
        .onChange(of: container.dataVersion) { _, _ in viewModel.reload() }
    }
}

#Preview("Shopping List") {
    NavigationStack {
        ShoppingListScreen(dayRange: 1...7)
    }
    .environment(AppContainer.preview())
    .preferredColorScheme(.dark)
}
