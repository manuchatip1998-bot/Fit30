//
//  ProgramTests.swift
//  Fit30Tests
//

import Foundation
import Testing
@testable import Fit30

@Suite("30-day workout program")
struct ProgramTests {
    let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Bangkok") ?? .current
        return calendar
    }()

    /// Monday 30 Nov 2026.
    var monday: Date { calendar.date(from: DateComponents(year: 2026, month: 11, day: 30)) ?? .now }

    var service: WorkoutProgramService { WorkoutProgramService(calendar: calendar) }

    @Test("Program has 30 days and follows the weekday split")
    func weeklySplit() {
        let program = service.program(startDate: monday)
        #expect(program.count == 30)
        let expected: [WorkoutFocus] = [.push, .pull, .legs, .cardio, .upper, .fullBody, .recovery]
        for (index, focus) in expected.enumerated() {
            #expect(program[index].focus == focus)
            #expect(program[index + 7].focus == focus)
        }
        #expect(program[28].weekNumber == 5)
    }

    @Test("Split follows the real weekday when starting mid-week")
    func midWeekStart() {
        let wednesday = monday.adding(days: 2, calendar: calendar)
        #expect(service.day(1, startDate: wednesday).focus == .legs)
    }

    @Test("Never programs jumping or burpees", arguments: [false, true])
    func noJumping(kneePainMode: Bool) {
        var options = WorkoutProgramService.Options()
        options.kneePainMode = kneePainMode
        for day in service.program(startDate: monday, options: options) {
            for prescription in day.exercises {
                let name = prescription.exercise.name.lowercased()
                #expect(!prescription.exercise.involvesJumping)
                #expect(!name.contains("jump"))
                #expect(!name.contains("burpee"))
                #expect(prescription.exercise.kneeStress < .high)
            }
        }
    }

    @Test("Knee pain mode swaps knee-loading exercises for alternatives")
    func kneePainMode() {
        var options = WorkoutProgramService.Options()
        options.kneePainMode = true
        let legs = service.day(3, startDate: monday, options: options)
        #expect(!legs.exercises.contains { $0.exercise.id == "goblet_box_squat" })
        #expect(legs.exercises.allSatisfy { $0.exercise.kneeStress < .moderate })
        #expect(legs.exercises.contains { $0.isSubstitute })
    }

    @Test("Missing pull-up bar removes pull-up exercises")
    func equipmentSubstitution() {
        var options = WorkoutProgramService.Options()
        options.equipment = [.dumbbells, .adjustableBench, .yogaMat]
        let pull = service.day(2, startDate: monday, options: options)
        #expect(!pull.exercises.contains { $0.exercise.equipment.contains(.pullUpBar) })
    }

    @Test("Every knee alternative exists and loads the knee less or equally")
    func alternativesExist() {
        for exercise in ExerciseLibrary.all {
            guard let id = exercise.kneeAlternativeID else { continue }
            let alternative = ExerciseLibrary.exercise(id: id)
            #expect(alternative != nil, "\(exercise.id) → \(id)")
            if let alternative {
                #expect(alternative.kneeStress <= exercise.kneeStress)
            }
        }
    }

    @Test("Day number mapping clamps to 1…30")
    func dayMapping() {
        #expect(service.dayNumber(for: monday, startDate: monday) == 1)
        #expect(service.dayNumber(for: monday.adding(days: 29, calendar: calendar), startDate: monday) == 30)
        #expect(service.dayNumber(for: monday.adding(days: 30, calendar: calendar), startDate: monday) == nil)
        #expect(service.currentDayNumber(startDate: monday, today: monday.adding(days: -3, calendar: calendar)) == 1)
        #expect(service.currentDayNumber(startDate: monday, today: monday.adding(days: 90, calendar: calendar)) == 30)
    }
}

@Suite("Progressive overload")
struct ProgressiveOverloadTests {
    let bench = ExerciseLibrary.exercise(id: "db_bench_press")!
    let template = ExerciseTemplate.strength("db_bench_press", sets: 4, reps: 10, rest: 90)

    @Test("Weeks 1–4 follow 4×10 → 4×12 → +2.5 kg 4×10 → 4×12")
    func doubleProgression() {
        let w1 = ProgressiveOverloadEngine.resolve(template, exercise: bench, week: 1)
        let w2 = ProgressiveOverloadEngine.resolve(template, exercise: bench, week: 2)
        let w3 = ProgressiveOverloadEngine.resolve(template, exercise: bench, week: 3)
        let w4 = ProgressiveOverloadEngine.resolve(template, exercise: bench, week: 4)
        #expect(w1.sets == 4 && w1.reps == 10 && w1.weight == WeightRange(12, 15))
        #expect(w2.reps == 12 && w2.weight == WeightRange(12, 15))
        #expect(w3.reps == 10 && w3.weight == WeightRange(14.5, 17.5))
        #expect(w4.reps == 12 && w4.weight == WeightRange(14.5, 17.5))
    }

    @Test("Easy session with all reps → increase dumbbell")
    func increaseAdvice() {
        let history = [ExercisePerformance(date: .now, exerciseID: bench.id, weightKg: 15, repsPerSet: [10, 10, 10, 10], targetReps: 10, feel: .easy)]
        let advice = ProgressiveOverloadEngine.advice(for: bench, history: history)
        #expect(advice?.direction == .increase)
        #expect(advice?.suggestedKg == 17.5)
    }

    @Test("Pain → decrease and suggest the alternative")
    func painAdvice() {
        let history = [ExercisePerformance(date: .now, exerciseID: bench.id, weightKg: 15, repsPerSet: [8], targetReps: 10, feel: .pain)]
        #expect(ProgressiveOverloadEngine.advice(for: bench, history: history)?.direction == .decrease)
    }

    @Test("Hard session with missed reps → hold weight")
    func holdAdvice() {
        let history = [ExercisePerformance(date: .now, exerciseID: bench.id, weightKg: 15, repsPerSet: [10, 9, 8, 7], targetReps: 10, feel: .hard)]
        #expect(ProgressiveOverloadEngine.advice(for: bench, history: history)?.direction == .hold)
    }
}
