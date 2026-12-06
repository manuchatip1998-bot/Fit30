//
//  WaterTrackerScreen.swift
//  Fit30
//
//  Goal 3.5–4.0 L · quick buttons 250/500/750/1000 ml · animated bottle ·
//  history and reminders.
//

import SwiftUI
import Charts
import Observation

@MainActor
@Observable
final class WaterTrackerViewModel {
    private let container: AppContainer

    private(set) var totalMl = 0
    private(set) var goalMl = 3750
    private(set) var entries: [WaterEntry] = []
    private(set) var history: [(date: Date, ml: Int)] = []
    var remindersEnabled = true
    var reminderIntervalHours = 2
    var customAmount = 300

    static let quickAmounts = [250, 500, 750, 1000]

    init(container: AppContainer) {
        self.container = container
    }

    func load() {
        let profile = container.profile
        goalMl = profile.waterGoalMl
        remindersEnabled = profile.reminderWaterEnabled
        reminderIntervalHours = profile.reminderWaterIntervalHours
        entries = container.waterRepository.entries(on: .now)
        totalMl = entries.reduce(0) { $0 + $1.amountMl }
        let totals = container.waterRepository.dailyTotals(in: .lastDays(7))
        history = (0..<7).reversed().map { offset in
            let day = Date.now.startOfDay.adding(days: -offset)
            return (day, totals[day] ?? 0)
        }
    }

    var progress: Double { goalMl == 0 ? 0 : Double(totalMl) / Double(goalMl) }
    var remainingMl: Int { max(goalMl - totalMl, 0) }
    var glassesRemaining: Int { Int((Double(remainingMl) / 250).rounded(.up)) }
    var goalDaysThisWeek: Int { history.filter { $0.ml >= goalMl }.count }

    func add(_ amount: Int) {
        container.addWater(amount)
        load()
    }

    func delete(_ entry: WaterEntry) {
        container.waterRepository.delete(entry)
        container.notifyDataChanged()
        load()
    }

    func setGoal(_ ml: Int) {
        let profile = container.profile
        profile.waterGoalMl = ml
        container.profileRepository.save()
        container.notifyDataChanged()
        load()
    }

    func saveReminders() {
        let profile = container.profile
        profile.reminderWaterEnabled = remindersEnabled
        profile.reminderWaterIntervalHours = reminderIntervalHours
        container.profileRepository.save()
        container.rescheduleNotifications()
    }
}

struct WaterTrackerScreen: View {
    @Environment(AppContainer.self) private var container

    var body: some View {
        WaterTrackerView(viewModel: WaterTrackerViewModel(container: container))
    }
}

struct WaterTrackerView: View {
    @Environment(AppContainer.self) private var container
    @State private var viewModel: WaterTrackerViewModel
    @State private var addTrigger = 0

    init(viewModel: WaterTrackerViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.l) {
                bottleCard
                quickAddCard
                historyCard
                todayLog
                settingsCard
            }
            .padding(.horizontal)
            .padding(.bottom, Theme.Spacing.xxl)
        }
        .fit30ScreenBackground()
        .navigationTitle("Water")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.impact(weight: .medium), trigger: addTrigger)
        .task { viewModel.load() }
        .onChange(of: container.dataVersion) { _, _ in viewModel.load() }
    }

    private var bottleCard: some View {
        HStack(spacing: Theme.Spacing.l) {
            WaterBottleView(progress: min(viewModel.progress, 1))
                .frame(height: 230)

            VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                Text(Double(viewModel.totalMl).litersText)
                    .font(.largeTitle.bold().monospacedDigit())
                    .contentTransition(.numericText())
                Text("of \(Double(viewModel.goalMl).litersText) goal")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text("\(Int((viewModel.progress * 100).rounded()))%")
                    .font(.title2.bold().monospacedDigit())
                    .foregroundStyle(Fit30Palette.water)
                    .contentTransition(.numericText())
                if viewModel.remainingMl > 0 {
                    Label("\(viewModel.glassesRemaining) glasses to go", systemImage: "cup.and.saucer.fill")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } else {
                    Label("Goal reached!", systemImage: "checkmark.seal.fill")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Fit30Palette.success)
                }
            }
            Spacer(minLength: 0)
        }
        .glassCard(tint: Fit30Palette.water)
        .accessibilityElement(children: .combine)
    }

    private var quickAddCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            SectionHeader(title: "Quick Add")
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xs), count: 4), spacing: Theme.Spacing.xs) {
                ForEach(WaterTrackerViewModel.quickAmounts, id: \.self) { amount in
                    Button {
                        addTrigger += 1
                        withAnimation(Theme.Motion.spring) { viewModel.add(amount) }
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: icon(for: amount))
                                .font(.title3)
                            Text(amount >= 1000 ? "1 L" : "\(amount)")
                                .font(.subheadline.bold().monospacedDigit())
                            if amount < 1000 {
                                Text("ml").font(.caption2).foregroundStyle(.secondary)
                            }
                        }
                        .frame(maxWidth: .infinity, minHeight: 78)
                        .foregroundStyle(Fit30Palette.water)
                        .background(Fit30Palette.water.opacity(0.14), in: RoundedRectangle(cornerRadius: Theme.Radius.medium, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Add \(amount) millilitres")
                }
            }

            HStack {
                Stepper(value: $viewModel.customAmount, in: 50...2000, step: 50) {
                    Text("Custom: \(viewModel.customAmount) ml")
                        .font(.subheadline.monospacedDigit())
                }
                Button("Add") {
                    addTrigger += 1
                    withAnimation(Theme.Motion.spring) { viewModel.add(viewModel.customAmount) }
                }
                .buttonStyle(PillButtonStyle(tint: Fit30Palette.water, isSelected: true))
            }
        }
        .glassCard()
    }

    private var historyCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            SectionHeader(title: "Last 7 Days", subtitle: "Goal reached on \(viewModel.goalDaysThisWeek) of 7 days")
            Chart {
                ForEach(viewModel.history, id: \.date) { item in
                    BarMark(
                        x: .value("Day", item.date, unit: .day),
                        y: .value("Litres", Double(item.ml) / 1000)
                    )
                    .foregroundStyle(item.ml >= viewModel.goalMl ? Fit30Palette.water : Fit30Palette.water.opacity(0.45))
                    .cornerRadius(6)
                }
                RuleMark(y: .value("Goal", Double(viewModel.goalMl) / 1000))
                    .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                    .foregroundStyle(Theme.accent)
                    .annotation(position: .top, alignment: .leading) {
                        Text("Goal").font(.caption2).foregroundStyle(Theme.accent)
                    }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day)) { _ in
                    AxisValueLabel(format: .dateTime.weekday(.narrow))
                }
            }
            .chartYAxisLabel("L")
            .frame(height: 180)
            .accessibilityLabel("Water intake for the last 7 days")
        }
        .glassCard()
    }

    @ViewBuilder
    private var todayLog: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            SectionHeader(title: "Today's Log", subtitle: "\(viewModel.entries.count) entries")
            if viewModel.entries.isEmpty {
                Text("No water logged yet. Start with a glass now!")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(viewModel.entries) { entry in
                    HStack {
                        Image(systemName: sourceIcon(entry.source))
                            .foregroundStyle(Fit30Palette.water)
                            .frame(width: 24)
                        Text("\(entry.amountMl) ml")
                            .font(.subheadline.weight(.semibold).monospacedDigit())
                        Text(entry.source.capitalized)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(entry.date.formatted(date: .omitted, time: .shortened))
                            .font(.footnote.monospacedDigit())
                            .foregroundStyle(.secondary)
                        Button(role: .destructive) {
                            withAnimation { viewModel.delete(entry) }
                        } label: {
                            Image(systemName: "trash")
                                .font(.footnote)
                        }
                        .buttonStyle(.borderless)
                        .accessibilityLabel("Delete \(entry.amountMl) millilitres at \(entry.date.formatted(date: .omitted, time: .shortened))")
                    }
                    .padding(.vertical, 2)
                }
            }
        }
        .glassCard()
    }

    private var settingsCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            SectionHeader(title: "Goal & Reminders")
            Picker("Daily goal", selection: Binding(
                get: { viewModel.goalMl },
                set: { viewModel.setGoal($0) }
            )) {
                ForEach([3500, 3750, 4000], id: \.self) { ml in
                    Text(Double(ml).litersText).tag(ml)
                }
            }
            .pickerStyle(.segmented)

            Toggle("Water reminders", isOn: $viewModel.remindersEnabled)
                .onChange(of: viewModel.remindersEnabled) { _, _ in viewModel.saveReminders() }
            if viewModel.remindersEnabled {
                Stepper("Every \(viewModel.reminderIntervalHours) h (9 AM–9 PM)", value: $viewModel.reminderIntervalHours, in: 1...4)
                    .onChange(of: viewModel.reminderIntervalHours) { _, _ in viewModel.saveReminders() }
            }
            Text("Water logged here is also saved to Apple Health when Health sync is on.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .glassCard()
    }

    private func icon(for amount: Int) -> String {
        switch amount {
        case ..<300: "cup.and.saucer.fill"
        case ..<600: "waterbottle.fill"
        case ..<900: "waterbottle"
        default: "drop.fill"
        }
    }

    private func sourceIcon(_ source: String) -> String {
        switch source {
        case "watch": "applewatch"
        case "widget": "square.grid.2x2.fill"
        case "notification": "bell.fill"
        case "health": "heart.fill"
        default: "iphone"
        }
    }
}

#Preview("Water") {
    NavigationStack { WaterTrackerScreen() }
        .environment(AppContainer.preview())
        .preferredColorScheme(.dark)
}
