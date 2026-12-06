//
//  WorkoutDayViewModel.swift
//  Fit30
//

import Foundation
import Observation

@MainActor
@Observable
final class WorkoutDayViewModel {
    struct Item: Identifiable {
        let prescription: ExercisePrescription
        let isCompleted: Bool
        let completedSets: Int
        let feel: ExerciseFeel?

        var id: String { prescription.id }
    }

    let dayNumber: Int
    @ObservationIgnored private let container: AppContainer

    private(set) var day: WorkoutDay?
    private(set) var items: [Item] = []
    private(set) var isCompleted = false
    private(set) var isStarted = false
    private(set) var hasKneeInjury = false
    private(set) var kneePainMode = false
    private(set) var durationSeconds = 0
    private(set) var caloriesBurned = 0
    /// Bumped on every toggle so the view can play a haptic.
    private(set) var toggleCount = 0

    init(container: AppContainer, dayNumber: Int) {
        self.container = container
        self.dayNumber = dayNumber
    }

    var completedCount: Int { items.filter(\.isCompleted).count }

    var progress: Double {
        items.isEmpty ? 0 : Double(completedCount) / Double(items.count)
    }

    var isToday: Bool {
        guard let day else { return false }
        return Calendar.current.isDateInToday(day.date)
    }

    var isFuture: Bool {
        guard let day else { return false }
        return day.date > Date.now.endOfDay
    }

    var startButtonTitle: String {
        if isCompleted { return "Do It Again" }
        return isStarted ? "Resume Workout" : "Start Workout"
    }

    func load() {
        let profile = container.profile
        hasKneeInjury = profile.hasKneeInjury
        kneePainMode = profile.kneePainMode

        let day = container.workoutDay(dayNumber)
        self.day = day
        let log = container.workoutRepository.log(forDay: dayNumber)
        isCompleted = log?.isCompleted ?? false
        isStarted = log.map { $0.completedExerciseCount > 0 || $0.exercises.contains { $0.completedSets > 0 } } ?? false
        durationSeconds = log?.durationSeconds ?? 0
        caloriesBurned = log?.caloriesBurned ?? 0

        let prescriptions = WorkoutPrescriptionResolver.effectivePrescriptions(for: day, log: log, container: container)
        items = prescriptions.map { prescription in
            let exerciseLog = log?.exercises.first { $0.order == prescription.order }
            return Item(
                prescription: prescription,
                isCompleted: exerciseLog?.isCompleted ?? false,
                completedSets: exerciseLog?.completedSets ?? 0,
                feel: exerciseLog?.feel
            )
        }
    }

    /// Checks/unchecks an exercise straight from the list (no live session).
    func toggle(_ item: Item) {
        guard let day else { return }
        let repository = container.workoutRepository
        let log = repository.log(forDay: dayNumber) ?? repository.startOrResume(day: day, kneeMode: kneePainMode)
        let exerciseLog = log.exercises.first { $0.order == item.prescription.order }
            ?? repository.addExercise(item.prescription, to: log)

        let markDone = !exerciseLog.isCompleted
        exerciseLog.isCompleted = markDone
        exerciseLog.completedAt = markDone ? .now : nil
        exerciseLog.sets = exerciseLog.sets.map { set in
            var copy = set
            copy.isDone = markDone
            return copy
        }

        if !markDone, log.isCompleted {
            log.isCompleted = false
            log.completedAt = nil
        }
        repository.save()
        toggleCount += 1

        let allDone = !log.exercises.isEmpty && log.exercises.allSatisfy(\.isCompleted)
        if markDone, allDone, !log.isCompleted {
            completeDay()
            return
        }
        container.notifyDataChanged()
        container.evaluateProgress()
        load()
    }

    /// Marks every exercise done and closes the day.
    func completeDay() {
        guard let day else { return }
        let repository = container.workoutRepository
        let log = repository.log(forDay: dayNumber) ?? repository.startOrResume(day: day, kneeMode: kneePainMode)
        for exerciseLog in log.exercises where !exerciseLog.isCompleted {
            exerciseLog.isCompleted = true
            exerciseLog.completedAt = .now
            exerciseLog.sets = exerciseLog.sets.map { set in
                var copy = set
                copy.isDone = true
                return copy
            }
        }

        let end = Date.now
        let estimatedSeconds = day.estimatedMinutes * 60
        if let started = log.startedAt, end.timeIntervalSince(started) > 4 * 3600 || end.timeIntervalSince(started) < 60 {
            // Logged from the list rather than a live session — use the estimate.
            log.startedAt = end.addingTimeInterval(-Double(estimatedSeconds))
        } else if log.startedAt == nil {
            log.startedAt = end.addingTimeInterval(-Double(estimatedSeconds))
        }

        let prescriptions = WorkoutPrescriptionResolver.effectivePrescriptions(for: day, log: log, container: container)
        let calories = WorkoutPrescriptionResolver.estimatedCalories(prescriptions: prescriptions, log: log)
        repository.complete(log, at: end, calories: calories, averageHeartRate: log.averageHeartRate)

        if container.profile.healthKitEnabled {
            let health = container.health
            let start = log.startedAt ?? end.addingTimeInterval(-Double(estimatedSeconds))
            let focus = day.focus
            Task { try? await health.saveWorkout(focus: focus, start: start, end: end, calories: Double(calories)) }
        }

        container.notifyDataChanged()
        container.celebrate(
            Celebration(
                title: "Day \(dayNumber) complete! 🔥",
                message: "\(day.focus.title) done · \(calories) kcal burned. +\(XPRules.workoutCompleted) XP",
                symbol: "checkmark.seal.fill"
            )
        )
        container.evaluateProgress()
        load()
    }

    func reset() {
        guard let log = container.workoutRepository.log(forDay: dayNumber) else { return }
        container.workoutRepository.reset(log)
        container.notifyDataChanged()
        load()
    }
}
