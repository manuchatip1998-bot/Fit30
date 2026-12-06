//
//  WorkoutProgramViewModel.swift
//  Fit30
//

import Foundation
import Observation

@MainActor
@Observable
final class WorkoutProgramViewModel {
    struct DayRow: Identifiable, Hashable {
        let day: WorkoutDay
        let isCompleted: Bool
        let completion: Double
        let isToday: Bool
        let isPast: Bool

        var id: Int { day.dayNumber }
        var isMissed: Bool { isPast && !isCompleted && completion == 0 }
    }

    struct WeekSection: Identifiable, Hashable {
        let week: Int
        let summary: String
        let rows: [DayRow]

        var id: Int { week }
        var completedCount: Int { rows.filter(\.isCompleted).count }
    }

    @ObservationIgnored private let container: AppContainer

    private(set) var sections: [WeekSection] = []
    private(set) var todayDayNumber = 1
    private(set) var currentWeek = 1
    private(set) var completedDays = 0
    private(set) var isProgramActive = true
    private(set) var programStartDate: Date = .now
    private(set) var hasKneeInjury = false
    private(set) var kneePainMode = false
    private(set) var streak = 0
    private(set) var isLoaded = false

    init(container: AppContainer) {
        self.container = container
    }

    var completion: Double {
        Double(completedDays) / Double(WorkoutProgramService.totalDays)
    }

    var weekSummary: String { ProgressiveOverloadEngine.weekSummary(for: currentWeek) }

    var todayRow: DayRow? {
        sections.lazy.flatMap(\.rows).first { $0.day.dayNumber == todayDayNumber }
    }

    var programEndDate: Date {
        programStartDate.adding(days: WorkoutProgramService.totalDays - 1)
    }

    func load() {
        let profile = container.profile
        let service = container.programService
        programStartDate = profile.programStartDate
        hasKneeInjury = profile.hasKneeInjury
        kneePainMode = profile.kneePainMode
        todayDayNumber = container.todayDayNumber
        currentWeek = service.weekNumber(forDay: todayDayNumber)
        isProgramActive = container.isProgramActive
        streak = container.currentStreak

        let program = service.program(startDate: programStartDate, options: container.programOptions)
        let logs = Dictionary(
            container.workoutRepository.allLogs().map { ($0.dayNumber, $0) },
            uniquingKeysWith: { first, _ in first }
        )
        let calendar = Calendar.current
        let today = Date.now.startOfDay

        let rows = program.map { day -> DayRow in
            let log = logs[day.dayNumber]
            return DayRow(
                day: day,
                isCompleted: log?.isCompleted ?? false,
                completion: log?.completionRatio ?? 0,
                isToday: calendar.isDate(day.date, inSameDayAs: .now),
                isPast: day.date < today
            )
        }
        completedDays = rows.filter(\.isCompleted).count

        sections = Dictionary(grouping: rows, by: { $0.day.weekNumber })
            .keys
            .sorted()
            .map { week in
                WeekSection(
                    week: week,
                    summary: ProgressiveOverloadEngine.weekSummary(for: week),
                    rows: rows.filter { $0.day.weekNumber == week }
                )
            }
        isLoaded = true
    }

    func setKneePainMode(_ isOn: Bool) {
        let profile = container.profile
        guard profile.kneePainMode != isOn else { return }
        profile.kneePainMode = isOn
        profile.updatedAt = .now
        container.profileRepository.save()
        kneePainMode = isOn
        container.haptics.play(.selection)
        container.notifyDataChanged()
        load()
    }
}
