//
//  WorkoutProgramService.swift
//  Fit30
//
//  Generates the 30-day program. The focus of each day comes from the real
//  weekday (Monday = Push … Sunday = Recovery) and each 7-day block applies
//  the next progressive-overload step.
//

import Foundation

struct WorkoutProgramService: Sendable {
    static let totalDays = 30

    struct Options: Hashable, Sendable {
        var bodyWeightKg: Double = 95
        var kneePainMode: Bool = false
        var equipment: Set<Equipment> = Set(Equipment.allCases)
        var conditions: Set<MedicalCondition> = [.kneeInjury, .g6pdDeficiency]
    }

    var safety = InjurySafetyService()
    var calendar: Calendar = .current

    // MARK: Calendar mapping

    func date(forDay day: Int, startDate: Date) -> Date {
        calendar.startOfDay(for: startDate).adding(days: day - 1, calendar: calendar)
    }

    /// Program day for a date, or `nil` when outside the 30 days.
    func dayNumber(for date: Date, startDate: Date) -> Int? {
        let offset = startDate.days(until: date, calendar: calendar)
        let day = offset + 1
        return (1...Self.totalDays).contains(day) ? day : nil
    }

    /// Today's program day, clamped to 1…30.
    func currentDayNumber(startDate: Date, today: Date = .now) -> Int {
        let day = startDate.days(until: today, calendar: calendar) + 1
        return min(max(day, 1), Self.totalDays)
    }

    func weekNumber(forDay day: Int) -> Int { (max(day, 1) - 1) / 7 + 1 }

    func focus(forDay day: Int, startDate: Date) -> WorkoutFocus {
        let weekday = calendar.component(.weekday, from: date(forDay: day, startDate: startDate))
        return WorkoutFocus.forWeekday(weekday)
    }

    // MARK: Generation

    func day(_ number: Int, startDate: Date, options: Options = Options()) -> WorkoutDay {
        let dayNumber = min(max(number, 1), Self.totalDays)
        let week = weekNumber(forDay: dayNumber)
        let focus = self.focus(forDay: dayNumber, startDate: startDate)

        let prescriptions = WorkoutTemplates.exercises(for: focus)
            .enumerated()
            .compactMap { index, template -> ExercisePrescription? in
                guard let original = ExerciseLibrary.exercise(id: template.exerciseID) else { return nil }
                let resolution = safety.resolve(
                    original,
                    kneePainMode: options.kneePainMode,
                    conditions: options.conditions,
                    equipment: options.equipment
                )
                let exercise = resolution.exercise
                guard safety.isProgrammable(exercise) else { return nil }
                return prescription(
                    for: exercise,
                    template: template,
                    week: week,
                    dayNumber: dayNumber,
                    order: index,
                    bodyWeightKg: options.bodyWeightKg,
                    isSubstitute: resolution.isSubstitute,
                    originalID: resolution.originalID
                )
            }

        return WorkoutDay(
            dayNumber: dayNumber,
            weekNumber: week,
            date: date(forDay: dayNumber, startDate: startDate),
            focus: focus,
            exercises: prescriptions,
            warmUp: WorkoutTemplates.warmUp(for: focus),
            coolDown: WorkoutTemplates.coolDown(for: focus)
        )
    }

    func program(startDate: Date, options: Options = Options()) -> [WorkoutDay] {
        (1...Self.totalDays).map { day($0, startDate: startDate, options: options) }
    }

    /// Builds a prescription for any exercise using a template's volume
    /// (used when the user swaps an exercise manually).
    func prescription(
        for exercise: Exercise,
        template: ExerciseTemplate,
        week: Int,
        dayNumber: Int,
        order: Int,
        bodyWeightKg: Double,
        isSubstitute: Bool = false,
        originalID: String? = nil
    ) -> ExercisePrescription {
        let resolved = ProgressiveOverloadEngine.resolve(template, exercise: exercise, week: week)
        let sides = exercise.isUnilateral ? 2.0 : 1.0
        let workSeconds: Double = {
            if let minutes = resolved.minutes { return Double(minutes * 60) }
            if let seconds = resolved.seconds { return Double(seconds) * sides }
            return Double((resolved.reps ?? 10) * 4) * sides
        }()
        let totalSeconds = resolved.minutes != nil
            ? workSeconds
            : Double(resolved.sets) * workSeconds + Double(max(resolved.sets - 1, 0) * template.restSeconds) + 60
        let minutes = max(Int((totalSeconds / 60).rounded()), 1)
        let calories = CalorieEstimator.calories(met: exercise.met, bodyWeightKg: bodyWeightKg, minutes: totalSeconds / 60)

        return ExercisePrescription(
            dayNumber: dayNumber,
            order: order,
            exercise: exercise,
            sets: resolved.sets,
            reps: resolved.reps,
            seconds: resolved.seconds,
            minutes: resolved.minutes,
            restSeconds: template.restSeconds,
            recommendedWeight: resolved.weight,
            overload: resolved.step,
            estimatedCalories: calories,
            estimatedMinutes: minutes,
            isSubstitute: isSubstitute,
            originalExerciseID: originalID
        )
    }

    /// Re-prescribes a slot with a different exercise (e.g. the knee alternative).
    func swap(_ prescription: ExercisePrescription, with exercise: Exercise, startDate: Date, options: Options) -> ExercisePrescription {
        let focus = self.focus(forDay: prescription.dayNumber, startDate: startDate)
        let templates = WorkoutTemplates.exercises(for: focus)
        let template = templates.indices.contains(prescription.order)
            ? templates[prescription.order]
            : ExerciseTemplate.strength(exercise.id)
        return self.prescription(
            for: exercise,
            template: template,
            week: weekNumber(forDay: prescription.dayNumber),
            dayNumber: prescription.dayNumber,
            order: prescription.order,
            bodyWeightKg: options.bodyWeightKg,
            isSubstitute: true,
            originalID: prescription.exercise.id
        )
    }
}
