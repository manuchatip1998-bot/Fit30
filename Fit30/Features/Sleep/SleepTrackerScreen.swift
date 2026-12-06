//
//  SleepTrackerScreen.swift
//  Fit30
//
//  Goal 7.5–8 h · sleep time, wake time and sleep score.
//

import SwiftUI
import Charts
import Observation

@MainActor
@Observable
final class SleepTrackerViewModel {
    private let container: AppContainer

    var bedtime: Date
    var wakeTime: Date
    var quality = 3
    private(set) var lastNight: SleepEntry?
    private(set) var history: [SleepEntry] = []
    private(set) var goalHours: Double = 7.75
    private(set) var targetBedtimeMinutes = 22 * 60 + 30
    private(set) var isImporting = false
    private(set) var importMessage: String?
    var saveTrigger = 0

    init(container: AppContainer) {
        self.container = container
        let wake = Date.at(minutes: 6 * 60 + 30)
        wakeTime = wake
        bedtime = wake.addingTimeInterval(-8 * 3600)
    }

    func load() {
        let profile = container.profile
        goalHours = profile.sleepGoalHours
        targetBedtimeMinutes = profile.reminderBedtimeMinutes
        lastNight = container.sleepRepository.entry(forWakeDay: .now)
        history = container.sleepRepository.entries(in: .lastDays(14))
        if let lastNight {
            bedtime = lastNight.bedtime
            wakeTime = lastNight.wakeTime
            quality = lastNight.quality
        } else {
            let wake = Date.at(minutes: 6 * 60 + 30)
            wakeTime = wake
            bedtime = Date.at(minutes: targetBedtimeMinutes, on: wake.adding(days: -1))
        }
    }

    /// Bedtime may be entered as "today 22:30"; treat it as the previous evening when after the wake time.
    private var normalizedBedtime: Date {
        bedtime >= wakeTime ? bedtime.adding(days: -1) : bedtime
    }

    var duration: TimeInterval { wakeTime.timeIntervalSince(normalizedBedtime) }

    var previewScore: Int {
        SleepScoreCalculator.score(
            bedtime: normalizedBedtime,
            wakeTime: wakeTime,
            goalHours: goalHours,
            targetBedtimeMinutes: targetBedtimeMinutes,
            quality: quality
        )
    }

    var averageHours: Double? {
        let recent = history.suffix(7)
        guard !recent.isEmpty else { return nil }
        return recent.reduce(0) { $0 + $1.hours } / Double(recent.count)
    }

    var isDurationValid: Bool { duration > 3600 && duration < 16 * 3600 }

    func save() {
        guard isDurationValid else { return }
        let bed = normalizedBedtime
        let entry = container.sleepRepository.upsert(
            bedtime: bed,
            wakeTime: wakeTime,
            quality: quality,
            score: previewScore,
            source: "app"
        )
        if container.profile.healthKitEnabled {
            let health = container.health
            let wake = wakeTime
            Task { try? await health.saveSleep(bedtime: bed, wakeTime: wake) }
        }
        lastNight = entry
        saveTrigger += 1
        if entry.hours >= goalHours - 0.25 {
            container.celebrate(Celebration(title: "Sleep goal hit", message: "\(entry.duration.hoursMinutesText) of quality recovery.", symbol: "moon.stars.fill"))
        }
        container.notifyDataChanged()
        container.evaluateProgress()
        load()
    }

    func importFromHealth() async {
        guard container.health.isAvailable else {
            importMessage = "Apple Health isn't available on this device."
            return
        }
        isImporting = true
        defer { isImporting = false }
        if !container.profile.healthKitEnabled {
            try? await container.health.requestAuthorization()
        }
        if let sample = await container.health.lastNightSleep() {
            bedtime = sample.start
            wakeTime = sample.end
            importMessage = "Imported \(sample.asleepDuration.hoursMinutesText) asleep from Apple Health."
        } else {
            importMessage = "No sleep data found in Apple Health for last night."
        }
    }
}

struct SleepTrackerScreen: View {
    @Environment(AppContainer.self) private var container

    var body: some View {
        SleepTrackerView(viewModel: SleepTrackerViewModel(container: container))
    }
}

struct SleepTrackerView: View {
    @Environment(AppContainer.self) private var container
    @State private var viewModel: SleepTrackerViewModel

    init(viewModel: SleepTrackerViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.l) {
                summaryCard
                logCard
                historyCard
                tipsCard
            }
            .padding(.horizontal)
            .padding(.bottom, Theme.Spacing.xxl)
        }
        .fit30ScreenBackground()
        .navigationTitle("Sleep")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.success, trigger: viewModel.saveTrigger)
        .task { viewModel.load() }
        .onChange(of: container.dataVersion) { _, _ in viewModel.load() }
    }

    private var summaryCard: some View {
        HStack(spacing: Theme.Spacing.l) {
            ScoreGauge(
                score: viewModel.lastNight?.score ?? 0,
                tint: Fit30Palette.sleep,
                lineWidth: 12,
                label: viewModel.lastNight.map { SleepScoreCalculator.label(for: $0.score) } ?? "No data"
            )
            .frame(width: 120, height: 120)

            VStack(alignment: .leading, spacing: 6) {
                Text("Last Night")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                if let entry = viewModel.lastNight {
                    Text(entry.duration.hoursMinutesText)
                        .font(.title.bold().monospacedDigit())
                    Label(entry.bedtime.formatted(date: .omitted, time: .shortened), systemImage: "bed.double.fill")
                        .font(.footnote)
                    Label(entry.wakeTime.formatted(date: .omitted, time: .shortened), systemImage: "sunrise.fill")
                        .font(.footnote)
                } else {
                    Text("Not logged")
                        .font(.title3.bold())
                }
                if let average = viewModel.averageHours {
                    Text("7-day avg \(average.formatted(decimals: 1)) h")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(Fit30Palette.sleep)
                }
            }
            Spacer(minLength: 0)
        }
        .glassCard(tint: Fit30Palette.sleep)
        .accessibilityElement(children: .combine)
    }

    private var logCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            SectionHeader(title: "Log Sleep", subtitle: "Goal \(viewModel.goalHours.formatted(decimals: 2)) h (7.5–8 h)")
            DatePicker("Sleep time", selection: $viewModel.bedtime, displayedComponents: [.date, .hourAndMinute])
            DatePicker("Wake time", selection: $viewModel.wakeTime, displayedComponents: [.date, .hourAndMinute])

            HStack {
                Text("Quality")
                Spacer()
                ForEach(1...5, id: \.self) { star in
                    Button {
                        viewModel.quality = star
                    } label: {
                        Image(systemName: star <= viewModel.quality ? "star.fill" : "star")
                            .foregroundStyle(star <= viewModel.quality ? Fit30Palette.carbs : .secondary)
                            .font(.title3)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(star) star\(star == 1 ? "" : "s")")
                    .accessibilityAddTraits(star == viewModel.quality ? .isSelected : [])
                }
            }

            HStack {
                Label(viewModel.duration.hoursMinutesText, systemImage: "clock")
                    .font(.subheadline.weight(.semibold).monospacedDigit())
                Spacer()
                Text("Score \(viewModel.previewScore)")
                    .font(.subheadline.weight(.semibold).monospacedDigit())
                    .foregroundStyle(Fit30Palette.sleep)
                    .contentTransition(.numericText())
            }

            if !viewModel.isDurationValid {
                Text("Check the times — sleep should be between 1 and 16 hours.")
                    .font(.footnote)
                    .foregroundStyle(Fit30Palette.warning)
            }

            Button {
                withAnimation(Theme.Motion.spring) { viewModel.save() }
            } label: {
                Label("Save Sleep", systemImage: "checkmark")
            }
            .buttonStyle(PrimaryButtonStyle(tint: Fit30Palette.sleep))
            .disabled(!viewModel.isDurationValid)

            Button {
                Task { await viewModel.importFromHealth() }
            } label: {
                if viewModel.isImporting {
                    ProgressView()
                } else {
                    Label("Import from Apple Health", systemImage: "heart.text.square.fill")
                }
            }
            .buttonStyle(SecondaryButtonStyle(tint: Fit30Palette.sleep))

            if let message = viewModel.importMessage {
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .glassCard()
    }

    private var historyCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            SectionHeader(title: "Last 14 Nights")
            if viewModel.history.isEmpty {
                ContentUnavailableView("No sleep logged", systemImage: "moon.zzz", description: Text("Log tonight's sleep to see trends."))
            } else {
                Chart {
                    RectangleMark(yStart: .value("Goal start", 7.5), yEnd: .value("Goal end", 8.0))
                        .foregroundStyle(Fit30Palette.sleep.opacity(0.15))
                    ForEach(viewModel.history) { entry in
                        BarMark(
                            x: .value("Night", entry.day, unit: .day),
                            y: .value("Hours", entry.hours)
                        )
                        .foregroundStyle(entry.hours >= 7.5 ? Fit30Palette.sleep : Fit30Palette.sleep.opacity(0.45))
                        .cornerRadius(5)
                    }
                }
                .chartYScale(domain: 0...10)
                .chartYAxisLabel("hours")
                .frame(height: 180)
                .accessibilityLabel("Sleep hours for the last 14 nights. Goal band 7.5 to 8 hours.")
            }
        }
        .glassCard()
    }

    private var tipsCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            SectionHeader(title: "Better Sleep, Better Fat Loss")
            ForEach([
                ("moon.fill", "Keep the same bedtime every night — even weekends."),
                ("cup.and.saucer.fill", "No caffeine after 2 PM."),
                ("thermometer.snowflake", "Cool, dark room (about 18–20 °C)."),
                ("iphone.slash", "Screens off 30 minutes before bed."),
                ("wind", "Try 5 minutes of box breathing in bed.")
            ], id: \.1) { item in
                Label(item.1, systemImage: item.0)
                    .font(.subheadline)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard()
    }
}

#Preview("Sleep") {
    NavigationStack { SleepTrackerScreen() }
        .environment(AppContainer.preview())
        .preferredColorScheme(.dark)
}
