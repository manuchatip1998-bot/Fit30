//
//  CalendarViewModel.swift
//  Fit30
//
//  Builds a Monday-first month grid with daily completion data:
//  workout, meals, water goal, sleep goal and weight log.
//

import Foundation
import Observation

struct CalendarDaySummary: Identifiable, Hashable {
    let date: Date
    let dayNumber: Int?
    let focus: WorkoutFocus?
    let workoutCompleted: Bool
    let exercisesCompleted: Int
    let exercisesTotal: Int
    let mealsEaten: Int
    let mealsPlanned: Int
    let waterMl: Int
    let waterGoalMl: Int
    let sleepHours: Double?
    let sleepGoalHours: Double
    let weightKg: Double?
    let isToday: Bool
    let isFuture: Bool

    var id: Date { date }

    var dayOfMonth: Int { Calendar.current.component(.day, from: date) }
    var waterGoalMet: Bool { waterGoalMl > 0 && waterMl >= waterGoalMl }
    var sleepGoalMet: Bool { (sleepHours ?? 0) >= sleepGoalHours - 0.25 }
    var mealRatio: Double { mealsPlanned > 0 ? min(Double(mealsEaten) / Double(mealsPlanned), 1) : 0 }
    var hasWorkoutProgress: Bool { workoutCompleted || exercisesCompleted > 0 }

    var workoutStatusText: String {
        guard dayNumber != nil else { return "Outside the 30-day program" }
        if workoutCompleted { return "Completed" }
        if exercisesCompleted > 0 { return "\(exercisesCompleted) of \(exercisesTotal) exercises" }
        return isFuture ? "Planned" : "Not done"
    }

    var accessibilityText: String {
        var parts = [date.formatted(date: .complete, time: .omitted)]
        if let dayNumber, let focus { parts.append("Program day \(dayNumber), \(focus.title)") }
        if isToday { parts.append("Today") }
        guard !isFuture else { return parts.joined(separator: ", ") }
        parts.append("Workout \(workoutStatusText.lowercased())")
        parts.append("\(mealsEaten) of \(mealsPlanned) meals eaten")
        parts.append(waterGoalMet ? "Water goal met" : "Water \((Double(waterMl) / 1000).formatted(decimals: 1)) litres")
        if let sleepHours { parts.append("Slept \(sleepHours.formatted(decimals: 1)) hours") }
        if let weightKg { parts.append("Weight \(weightKg.formatted(decimals: 1)) kilograms") }
        return parts.joined(separator: ", ")
    }
}

@MainActor
@Observable
final class CalendarViewModel {
    @ObservationIgnored let container: AppContainer
    @ObservationIgnored private let calendar = Calendar.current

    private(set) var month: Date = Date.now.startOfMonth
    var selectedDate: Date = Date.now.startOfDay
    private(set) var leadingBlanks = 0
    private(set) var days: [CalendarDaySummary] = []

    init(container: AppContainer) {
        self.container = container
    }

    var monthTitle: String { month.formatted(.dateTime.month(.wide).year()) }

    var weekdaySymbols: [String] {
        let symbols = calendar.veryShortWeekdaySymbols // Sunday first
        guard symbols.count == 7 else { return ["M", "T", "W", "T", "F", "S", "S"] }
        return Array(symbols[1...]) + [symbols[0]]
    }

    var isShowingCurrentMonth: Bool { calendar.isDate(month, equalTo: .now, toGranularity: .month) }

    var selectedSummary: CalendarDaySummary? {
        days.first { calendar.isDate($0.date, inSameDayAs: selectedDate) }
    }

    var monthStats: (workouts: Int, waterDays: Int, sleepDays: Int, fullMealDays: Int) {
        let past = days.filter { !$0.isFuture }
        return (
            past.filter(\.workoutCompleted).count,
            past.filter(\.waterGoalMet).count,
            past.filter { $0.sleepHours != nil && $0.sleepGoalMet }.count,
            past.filter { $0.mealsEaten >= $0.mealsPlanned }.count
        )
    }

    // MARK: Navigation

    func showPreviousMonth() { moveMonth(by: -1) }
    func showNextMonth() { moveMonth(by: 1) }

    func showToday() {
        month = Date.now.startOfMonth
        selectedDate = Date.now.startOfDay
        load()
    }

    func select(_ day: CalendarDaySummary) {
        selectedDate = day.date
    }

    private func moveMonth(by value: Int) {
        guard let next = calendar.date(byAdding: .month, value: value, to: month) else { return }
        month = next.startOfMonth
        selectedDate = calendar.isDate(month, equalTo: .now, toGranularity: .month) ? Date.now.startOfDay : month
        load()
    }

    // MARK: Loading

    func load() {
        let profile = container.profile
        let start = month
        guard let end = calendar.date(byAdding: .month, value: 1, to: start) else { return }
        let interval = DateInterval(start: start, end: end)

        let workouts = Dictionary(grouping: container.workoutRepository.logs(in: interval)) { $0.date.startOfDay }
        let meals = Dictionary(grouping: container.mealRepository.logs(in: interval).filter(\.isEaten)) { $0.date.startOfDay }
        let water = container.waterRepository.dailyTotals(in: interval)
        let sleeps = Dictionary(grouping: container.sleepRepository.entries(in: interval)) { $0.day.startOfDay }
        let weights = Dictionary(
            grouping: container.measurementRepository.measurements(in: interval).filter { $0.weightKg != nil }
        ) { $0.date.startOfDay }

        let firstWeekday = calendar.component(.weekday, from: start) // 1 = Sunday
        leadingBlanks = (firstWeekday + 5) % 7
        let dayCount = calendar.range(of: .day, in: .month, for: start)?.count ?? 30
        let today = Date.now.startOfDay

        days = (0..<dayCount).map { offset in
            let date = start.adding(days: offset, calendar: calendar)
            let dayNumber = container.programService.dayNumber(for: date, startDate: profile.programStartDate)
            let focus = dayNumber.map { container.programService.focus(forDay: $0, startDate: profile.programStartDate) }
            let log = workouts[date]?.first
            let plannedExercises = focus.map { WorkoutTemplates.exercises(for: $0).count } ?? 0
            return CalendarDaySummary(
                date: date,
                dayNumber: dayNumber,
                focus: focus,
                workoutCompleted: log?.isCompleted ?? false,
                exercisesCompleted: log?.completedExerciseCount ?? 0,
                exercisesTotal: log.map { $0.exercises.count } ?? plannedExercises,
                mealsEaten: meals[date]?.count ?? 0,
                mealsPlanned: MealType.allCases.count,
                waterMl: water[date] ?? 0,
                waterGoalMl: profile.waterGoalMl,
                sleepHours: sleeps[date]?.first?.hours,
                sleepGoalHours: profile.sleepGoalHours,
                weightKg: weights[date]?.compactMap(\.weightKg).last,
                isToday: date == today,
                isFuture: date > today
            )
        }
    }
}
