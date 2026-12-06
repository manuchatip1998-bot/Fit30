//
//  WorkoutSessionViewModel.swift
//  Fit30
//
//  Live workout: per-set tracking, rest timer, exercise navigation,
//  feel feedback, knee-pain swaps and finishing the workout.
//

import Foundation
import Observation

@MainActor
@Observable
final class WorkoutSessionViewModel {
    struct Summary: Equatable {
        let duration: TimeInterval
        let calories: Int
        let setsDone: Int
        let exercisesDone: Int
        let exercisesTotal: Int
        let volumeKg: Double
    }

    let dayNumber: Int
    @ObservationIgnored private let container: AppContainer

    private(set) var day: WorkoutDay?
    private(set) var log: WorkoutLog?
    private(set) var prescriptions: [ExercisePrescription] = []
    private(set) var currentIndex = 0
    private(set) var sessionStart: Date = .now

    // Rest timer (computed from an end date so it survives backgrounding)
    private(set) var restEndDate: Date?
    private(set) var restTotalSeconds = 0

    // Feedback
    var isShowingFeelPicker = false
    private(set) var feelExerciseOrder: Int?
    var painAlternative: ExercisePrescription?
    private(set) var painExerciseOrder: Int?

    // Completion
    private(set) var summary: Summary?
    private(set) var allExercisesDone = false

    // Haptic triggers
    private(set) var setCompletedCount = 0
    private(set) var restFinishedCount = 0
    private(set) var exerciseChangedCount = 0

    /// Bumped whenever a SwiftData set array is reassigned so the UI redraws.
    private(set) var revision = 0

    init(container: AppContainer, dayNumber: Int) {
        self.container = container
        self.dayNumber = dayNumber
    }

    // MARK: Derived

    var currentPrescription: ExercisePrescription? {
        prescriptions.indices.contains(currentIndex) ? prescriptions[currentIndex] : nil
    }

    var currentLog: ExerciseLog? {
        guard let order = currentPrescription?.order else { return nil }
        return exerciseLog(order: order)
    }

    var currentSets: [SetEntry] {
        _ = revision
        return currentLog?.sets ?? []
    }

    var nextSetIndex: Int? { currentSets.firstIndex { !$0.isDone } }

    var isResting: Bool { restEndDate != nil }

    var hasPrevious: Bool { currentIndex > 0 }
    var hasNext: Bool { currentIndex < prescriptions.count - 1 }

    var nextPrescription: ExercisePrescription? {
        prescriptions.indices.contains(currentIndex + 1) ? prescriptions[currentIndex + 1] : nil
    }

    var overallProgress: Double {
        _ = revision
        guard let log else { return 0 }
        let total = log.exercises.reduce(0) { $0 + $1.sets.count }
        let done = log.exercises.reduce(0) { $0 + $1.completedSets }
        return total == 0 ? 0 : Double(done) / Double(total)
    }

    var completedExercises: Int {
        _ = revision
        return log?.completedExerciseCount ?? 0
    }

    var currentAlternative: ExercisePrescription? {
        guard let prescription = currentPrescription,
              let exercise = container.injurySafety.alternative(for: prescription.exercise) else { return nil }
        return swappedPrescription(prescription, to: exercise)
    }

    var weightStep: Double {
        let increment = currentPrescription?.exercise.weightIncrementKg ?? 2.5
        return increment > 0 ? increment : 2.5
    }

    // MARK: Loading

    func load() {
        let day = container.workoutDay(dayNumber)
        self.day = day
        let repository = container.workoutRepository
        let log = repository.startOrResume(day: day, kneeMode: container.profile.kneePainMode)
        for prescription in day.exercises where !log.exercises.contains(where: { $0.order == prescription.order }) {
            _ = repository.addExercise(prescription, to: log)
        }

        // A stale start time (e.g. started yesterday) would inflate the duration.
        let now = Date.now
        if let started = log.startedAt, now.timeIntervalSince(started) > 4 * 3600, !log.isCompleted {
            log.startedAt = now
            repository.save()
        }
        sessionStart = log.startedAt ?? now
        self.log = log

        prescriptions = WorkoutPrescriptionResolver.effectivePrescriptions(for: day, log: log, container: container)
        currentIndex = prescriptions.firstIndex { exerciseLog(order: $0.order)?.isCompleted == false } ?? 0
        allExercisesDone = !log.exercises.isEmpty && log.exercises.allSatisfy(\.isCompleted)
        revision += 1
    }

    private func exerciseLog(order: Int) -> ExerciseLog? {
        log?.exercises.first { $0.order == order }
    }

    // MARK: Sets

    func adjustReps(setIndex: Int, by delta: Int) {
        mutateSet(setIndex) { $0.reps = max($0.reps + delta, 0) }
    }

    func adjustWeight(setIndex: Int, by delta: Double) {
        mutateSet(setIndex) { $0.weightKg = max((($0.weightKg + delta) * 2).rounded() / 2, 0) }
    }

    func adjustSeconds(setIndex: Int, by delta: Int) {
        mutateSet(setIndex) { $0.seconds = max($0.seconds + delta, 0) }
    }

    /// Copies the edited weight to the remaining sets (common gym workflow).
    func applyWeightToRemainingSets(from setIndex: Int) {
        guard let exerciseLog = currentLog, exerciseLog.sets.indices.contains(setIndex) else { return }
        let weight = exerciseLog.sets[setIndex].weightKg
        var sets = exerciseLog.sets
        for index in sets.indices where index > setIndex && !sets[index].isDone {
            sets[index].weightKg = weight
        }
        exerciseLog.sets = sets
        persist()
    }

    func toggleSet(_ setIndex: Int) {
        guard let exerciseLog = currentLog, exerciseLog.sets.indices.contains(setIndex) else { return }
        if exerciseLog.sets[setIndex].isDone {
            undoSet(setIndex)
        } else {
            completeSet(setIndex)
        }
    }

    func completeSet(_ setIndex: Int) {
        guard let exerciseLog = currentLog, let prescription = currentPrescription,
              exerciseLog.sets.indices.contains(setIndex) else { return }
        var sets = exerciseLog.sets
        sets[setIndex].isDone = true
        exerciseLog.sets = sets
        setCompletedCount += 1

        if sets.allSatisfy(\.isDone) {
            exerciseLog.isCompleted = true
            exerciseLog.completedAt = .now
            restEndDate = nil
            feelExerciseOrder = prescription.order
            isShowingFeelPicker = true
        } else if prescription.restSeconds > 0 {
            startRest(seconds: prescription.restSeconds)
        }
        persist()
    }

    private func undoSet(_ setIndex: Int) {
        guard let exerciseLog = currentLog else { return }
        var sets = exerciseLog.sets
        sets[setIndex].isDone = false
        exerciseLog.sets = sets
        if exerciseLog.isCompleted {
            exerciseLog.isCompleted = false
            exerciseLog.completedAt = nil
        }
        allExercisesDone = false
        persist()
    }

    private func mutateSet(_ index: Int, _ change: (inout SetEntry) -> Void) {
        guard let exerciseLog = currentLog, exerciseLog.sets.indices.contains(index) else { return }
        var sets = exerciseLog.sets
        change(&sets[index])
        exerciseLog.sets = sets
        persist(notify: false)
    }

    private func persist(notify: Bool = true) {
        container.workoutRepository.save()
        revision += 1
        if notify { container.notifyDataChanged() }
    }

    // MARK: Rest timer

    func startRest(seconds: Int) {
        restTotalSeconds = seconds
        restEndDate = Date.now.addingTimeInterval(TimeInterval(seconds))
    }

    func adjustRest(by seconds: Int) {
        guard let end = restEndDate else { return }
        let newEnd = end.addingTimeInterval(TimeInterval(seconds))
        if newEnd <= .now {
            skipRest()
        } else {
            restEndDate = newEnd
            restTotalSeconds = max(restTotalSeconds + seconds, Int(newEnd.timeIntervalSinceNow.rounded(.up)))
        }
    }

    func skipRest() {
        restEndDate = nil
    }

    /// Called by the view when the countdown reaches zero.
    func restDidFinish(expectedEnd: Date) {
        guard restEndDate == expectedEnd else { return }
        restEndDate = nil
        restFinishedCount += 1
    }

    // MARK: Navigation

    func goToNext() {
        guard hasNext else { return }
        select(index: currentIndex + 1)
    }

    func goToPrevious() {
        guard hasPrevious else { return }
        select(index: currentIndex - 1)
    }

    func select(index: Int) {
        guard prescriptions.indices.contains(index) else { return }
        currentIndex = index
        restEndDate = nil
        exerciseChangedCount += 1
    }

    private func advanceAfterCompletion() {
        guard let log else { return }
        allExercisesDone = !log.exercises.isEmpty && log.exercises.allSatisfy(\.isCompleted)
        if allExercisesDone { return }
        let after = prescriptions.indices.dropFirst(currentIndex + 1).first { exerciseLog(order: prescriptions[$0].order)?.isCompleted == false }
        let before = prescriptions.indices.first { exerciseLog(order: prescriptions[$0].order)?.isCompleted == false }
        if let next = after ?? before {
            select(index: next)
        }
    }

    // MARK: Feel & knee pain

    func recordFeel(_ feel: ExerciseFeel) {
        isShowingFeelPicker = false
        guard let order = feelExerciseOrder, let exerciseLog = exerciseLog(order: order) else {
            advanceAfterCompletion()
            return
        }
        exerciseLog.feel = feel
        feelExerciseOrder = nil
        persist()

        if feel == .pain,
           let prescription = prescriptions.first(where: { $0.order == order }),
           let exercise = container.injurySafety.alternative(for: prescription.exercise) {
            painExerciseOrder = order
            painAlternative = swappedPrescription(prescription, to: exercise)
        } else {
            advanceAfterCompletion()
        }
    }

    func skipFeel() {
        isShowingFeelPicker = false
        feelExerciseOrder = nil
        advanceAfterCompletion()
    }

    /// Requests a swap of the current exercise (e.g. knee pain mid-exercise).
    func requestSwapCurrent() {
        guard let prescription = currentPrescription, let alternative = currentAlternative else { return }
        painExerciseOrder = prescription.order
        painAlternative = alternative
    }

    /// Replaces the exercise in its slot with the knee-friendly alternative.
    func confirmPainSwap() {
        guard let order = painExerciseOrder, let alternative = painAlternative,
              let exerciseLog = exerciseLog(order: order),
              let index = prescriptions.firstIndex(where: { $0.order == order }) else {
            dismissPainSwap()
            return
        }
        if exerciseLog.painReportedExerciseID == nil {
            // Keep the pain report on the original exercise for smart recommendations.
            exerciseLog.painReportedExerciseID = exerciseLog.exerciseID
            exerciseLog.painReportedAt = .now
        }
        exerciseLog.exerciseID = alternative.exercise.id
        exerciseLog.exerciseName = alternative.exercise.name
        exerciseLog.isSubstitute = true
        exerciseLog.targetSets = alternative.sets
        exerciseLog.targetReps = alternative.reps
        exerciseLog.targetSeconds = alternative.seconds
        exerciseLog.targetMinutes = alternative.minutes
        exerciseLog.recommendedWeightKg = alternative.recommendedWeight?.suggestedKg
        exerciseLog.sets = (0..<alternative.sets).map { _ in
            SetEntry(
                reps: alternative.reps ?? 0,
                weightKg: alternative.recommendedWeight?.suggestedKg ?? 0,
                seconds: alternative.seconds ?? (alternative.minutes ?? 0) * 60,
                isDone: false
            )
        }
        exerciseLog.isCompleted = false
        exerciseLog.completedAt = nil
        exerciseLog.feel = nil

        prescriptions[index] = alternative
        allExercisesDone = false
        painAlternative = nil
        painExerciseOrder = nil
        select(index: index)
        container.haptics.play(.warning)
        persist()
    }

    func dismissPainSwap() {
        painAlternative = nil
        painExerciseOrder = nil
        advanceAfterCompletion()
    }

    func enableKneePainMode() {
        let profile = container.profile
        guard !profile.kneePainMode else { return }
        profile.kneePainMode = true
        profile.updatedAt = .now
        container.profileRepository.save()
        container.notifyDataChanged()
    }

    private func swappedPrescription(_ prescription: ExercisePrescription, to exercise: Exercise) -> ExercisePrescription {
        container.programService.swap(
            prescription,
            with: exercise,
            startDate: container.profile.programStartDate,
            options: container.programOptions
        )
    }

    // MARK: Finish

    func finish() {
        guard let log, let day, summary == nil else { return }
        let end = Date.now
        if let started = log.startedAt, end.timeIntervalSince(started) > 4 * 3600 {
            log.startedAt = sessionStart
        }
        let calories = WorkoutPrescriptionResolver.estimatedCalories(prescriptions: prescriptions, log: log)
        container.workoutRepository.complete(log, at: end, calories: calories, averageHeartRate: log.averageHeartRate)
        restEndDate = nil

        let start = log.startedAt ?? sessionStart
        if container.profile.healthKitEnabled {
            let health = container.health
            let focus = day.focus
            Task { try? await health.saveWorkout(focus: focus, start: start, end: end, calories: Double(calories)) }
        }

        summary = Summary(
            duration: TimeInterval(log.durationSeconds),
            calories: calories,
            setsDone: log.exercises.reduce(0) { $0 + $1.completedSets },
            exercisesDone: log.completedExerciseCount,
            exercisesTotal: log.exercises.count,
            volumeKg: log.totalVolumeKg
        )
        revision += 1

        container.notifyDataChanged()
        container.celebrate(
            Celebration(
                title: "Workout complete! 💪",
                message: "Day \(dayNumber) · \(day.focus.title) · \(calories) kcal. +\(XPRules.workoutCompleted) XP",
                symbol: "trophy.fill"
            )
        )
        container.evaluateProgress()
    }
}
