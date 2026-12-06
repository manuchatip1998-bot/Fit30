//
//  LogicChecks/main.swift — run with `python3 Tools/typecheck.py logic`
//
//  Compiles the pure domain layer (no UI, no SwiftData) for macOS and
//  verifies the Fit30 safety and programming rules end-to-end.
//

import Foundation

var failures = 0
var passes = 0

func check(_ condition: @autoclosure () -> Bool, _ message: String) {
    if condition() {
        passes += 1
    } else {
        failures += 1
        print("❌ \(message)")
    }
}

var calendar = Calendar(identifier: .gregorian)
calendar.timeZone = TimeZone(identifier: "Asia/Bangkok")!
let monday = calendar.date(from: DateComponents(year: 2026, month: 11, day: 30))! // Monday

// MARK: Exercise library integrity

let safety = InjurySafetyService()
let ids = ExerciseLibrary.all.map(\.id)
check(Set(ids).count == ids.count, "Exercise IDs must be unique")
for exercise in ExerciseLibrary.all {
    check(!exercise.involvesJumping, "\(exercise.id) must not involve jumping")
    check(safety.isProgrammable(exercise), "\(exercise.id) must be programmable")
    check(!exercise.instructions.isEmpty, "\(exercise.id) needs instructions")
    check(!exercise.commonMistakes.isEmpty, "\(exercise.id) needs common mistakes")
    if let alt = exercise.kneeAlternativeID {
        check(ExerciseLibrary.exercise(id: alt) != nil, "\(exercise.id) alternative \(alt) must exist")
        check((ExerciseLibrary.exercise(id: alt)?.kneeStress ?? .high) <= exercise.kneeStress, "\(exercise.id) alternative must not load the knee more")
    }
    check(exercise.kneeStress < .moderate || exercise.kneeAlternativeID != nil, "\(exercise.id) with knee load needs an alternative")
}
for focus in WorkoutFocus.allCases {
    for template in WorkoutTemplates.exercises(for: focus) {
        check(ExerciseLibrary.exercise(id: template.exerciseID) != nil, "Template \(focus) references unknown \(template.exerciseID)")
    }
}

// MARK: Program

let service = WorkoutProgramService(calendar: calendar)
let program = service.program(startDate: monday)
check(program.count == 30, "Program has 30 days")
check(program[0].focus == .push, "Day 1 (Monday) is Push")
check(program[1].focus == .pull, "Day 2 (Tuesday) is Pull")
check(program[2].focus == .legs, "Day 3 (Wednesday) is Legs")
check(program[3].focus == .cardio, "Day 4 (Thursday) is Cardio")
check(program[4].focus == .upper, "Day 5 (Friday) is Upper")
check(program[5].focus == .fullBody, "Day 6 (Saturday) is Full Body")
check(program[6].focus == .recovery, "Day 7 (Sunday) is Recovery")
check(program[28].focus == .push && program[28].weekNumber == 5, "Day 29 is week 5 Push")
for day in program {
    check(!day.exercises.isEmpty, "Day \(day.dayNumber) has exercises")
    for p in day.exercises {
        let name = p.exercise.name.lowercased()
        check(!name.contains("jump") && !name.contains("burpee"), "Day \(day.dayNumber): \(p.exercise.name) is forbidden")
        check(p.estimatedCalories > 0 && p.estimatedMinutes > 0, "Day \(day.dayNumber): \(p.exercise.id) has estimates")
    }
}

// Progressive overload: Dumbbell Bench Press
func bench(_ week: Int) -> ExercisePrescription? {
    program.first { $0.weekNumber == week && $0.focus == .push }?.exercises.first { $0.exercise.id == "db_bench_press" }
}
check(bench(1)?.sets == 4 && bench(1)?.reps == 10 && bench(1)?.recommendedWeight == WeightRange(12, 15), "Week 1 bench 4×10 @ 12–15 kg")
check(bench(2)?.reps == 12 && bench(2)?.recommendedWeight == WeightRange(12, 15), "Week 2 bench 4×12 same weight")
check(bench(3)?.reps == 10 && bench(3)?.recommendedWeight == WeightRange(14.5, 17.5), "Week 3 bench +2.5 kg 4×10")
check(bench(4)?.reps == 12 && bench(4)?.recommendedWeight == WeightRange(14.5, 17.5), "Week 4 bench 4×12 at +2.5 kg")
check(bench(1)?.restSeconds == 90, "Bench rest 90 s")

// Knee pain mode swaps every exercise that has an alternative
var kneeOptions = WorkoutProgramService.Options()
kneeOptions.kneePainMode = true
let kneeProgram = service.program(startDate: monday, options: kneeOptions)
for day in kneeProgram {
    for p in day.exercises {
        check(p.exercise.kneeStress < .moderate, "Knee mode day \(day.dayNumber): \(p.exercise.id) still loads the knee")
    }
}
let kneeLegs = kneeProgram[2].exercises.map(\.exercise.id)
check(!kneeLegs.contains("goblet_box_squat"), "Knee mode removes box squats")

// Missing equipment
var noBar = WorkoutProgramService.Options()
noBar.equipment = [.dumbbells, .adjustableBench, .yogaMat]
let noBarPull = service.day(2, startDate: monday, options: noBar)
check(!noBarPull.exercises.contains { $0.exercise.equipment.contains(.pullUpBar) }, "No pull-up bar → no pull-up exercises")

// Overload advice
let benchExercise = ExerciseLibrary.exercise(id: "db_bench_press")!
let easy = [ExercisePerformance(date: monday, exerciseID: "db_bench_press", weightKg: 14, repsPerSet: [10, 10, 10, 10], targetReps: 10, feel: .easy)]
check(ProgressiveOverloadEngine.advice(for: benchExercise, history: easy)?.direction == .increase, "Easy + all reps → increase")
check(ProgressiveOverloadEngine.advice(for: benchExercise, history: easy)?.suggestedKg == 16.5, "Increase by 2.5 kg")
let pain = [ExercisePerformance(date: monday, exerciseID: "db_bench_press", weightKg: 14, repsPerSet: [10], targetReps: 10, feel: .pain)]
check(ProgressiveOverloadEngine.advice(for: benchExercise, history: pain)?.direction == .decrease, "Pain → decrease")

// MARK: Nutrition

let g6pd = G6PDSafetyService()
let mealIDs = MealLibrary.all.map(\.id)
check(Set(mealIDs).count == mealIDs.count, "Meal IDs must be unique")
for type in MealType.allCases {
    check(MealLibrary.meals(of: type).count >= 8, "At least 8 \(type.rawValue) recipes (have \(MealLibrary.meals(of: type).count))")
}
for meal in MealLibrary.all {
    check(g6pd.risk(for: meal) == .safe, "\(meal.id) must be G6PD-safe (got \(g6pd.risk(for: meal)))")
    check(!meal.ingredients.isEmpty && meal.instructions.count >= 3, "\(meal.id) needs ingredients and ≥3 steps")
    check(meal.cookingMinutes > 0, "\(meal.id) needs cooking time")
}
check(g6pd.risk(forIngredient: "Fava beans") == .avoid, "Fava beans flagged")
check(g6pd.risk(forIngredient: "ถั่วปากอ้า") == .avoid, "Thai fava beans flagged")
check(SupplementLibrary.all.contains { $0.g6pdRisk == .avoid }, "Unsafe supplements are marked avoid")
check(g6pd.recommendable(SupplementLibrary.all).allSatisfy { $0.g6pdRisk != .avoid }, "Recommendable supplements exclude avoid")

let mealService = MealPlanService()
let plans = mealService.allPlans
check(plans.count == 30, "30 meal plans (have \(plans.count))")
let combos = Set(plans.map { $0.meals.map(\.id).joined(separator: "|") })
check(combos.count == plans.count, "All 30 meal plans are different")
var outOfRange = 0
for plan in plans {
    let t = plan.totals
    if !mealService.isWithinTarget(t) {
        outOfRange += 1
        print("   Day \(plan.dayNumber): \(t.calories) kcal · P \(Int(t.protein)) · C \(Int(t.carbs)) · F \(Int(t.fat))")
    }
}
check(outOfRange == 0, "\(outOfRange) meal plan day(s) outside 2200–2400 kcal / 170–190 P / 180–220 C / 60–70 F")
for (a, b) in zip(plans, plans.dropFirst()) {
    check(a.lunch.id != b.lunch.id && a.dinner.id != b.dinner.id, "Day \(b.dayNumber) repeats yesterday's lunch/dinner")
}
if let first = plans.first {
    let alternatives = mealService.alternatives(for: first.lunch)
    check(!alternatives.isEmpty && alternatives.allSatisfy { $0.type == .lunch }, "Lunch alternatives are lunches")
    let list = ShoppingListBuilder.build(from: Array(plans.prefix(7)))
    check(!list.isEmpty, "Weekly shopping list is not empty")
}

// MARK: Recommendations, scores, levels

let engine = SmartRecommendationEngine()
let today = monday.adding(days: 20, calendar: calendar)
let flat = (0...20).map { WeightPoint(date: monday.adding(days: $0, calendar: calendar), kg: 93.0 + (($0 % 2 == 0) ? 0.1 : -0.1)) }
let falling = (0...20).map { WeightPoint(date: monday.adding(days: $0, calendar: calendar), kg: 95.0 - Double($0) * 0.12) }
check(engine.detectPlateau(weights: flat, today: today, calendar: calendar), "Flat weight for 2 weeks → plateau")
check(!engine.detectPlateau(weights: falling, today: today, calendar: calendar), "Falling weight → no plateau")
let input = RecommendationInput(today: today, weights: flat, averageProtein7d: 185, proteinTarget: 180, averageSteps7d: 9000, stepGoal: 8000, averageWaterMl7d: 3800, waterGoalMl: 3750, averageSleepHours7d: 7.8, sleepGoalHours: 7.75, exerciseHistory: easy, currentCalorieAdjustment: 0, recentPainReports: 0)
let recs = engine.recommendations(for: input)
check(recs.contains { $0.kind == .plateau && $0.calorieAdjustment == -150 }, "Plateau recommendation reduces 150 kcal")
check(recs.contains { $0.kind == .plateau && $0.bulletPoints.contains { $0.contains("2,000 steps") } }, "Plateau recommends +2,000 steps")
check(recs.contains { $0.kind == .increaseWeight }, "Easy exercise → increase dumbbell recommendation")

let days: Set<Date> = Set((0..<5).map { today.adding(days: -$0, calendar: calendar) })
check(StreakCalculator.currentStreak(completedDays: days, today: today, calendar: calendar) == 5, "Streak of 5")
check(LevelSystem.level(forXP: 0).level == 1 && LevelSystem.level(forXP: 250).level == 2 && LevelSystem.level(forXP: 749).level == 2, "Level thresholds")
let perfect = DailyMetrics(exerciseCompletion: 1, workoutCompleted: true, mealsEaten: 4, mealsPlanned: 4, caloriesConsumed: 2300, calorieTarget: 2300, proteinConsumed: 180, proteinTarget: 180, waterMl: 3750, waterGoalMl: 3750, sleepHours: 8, sleepGoalHours: 7.75, steps: 8000, stepGoal: 8000)
check(DailyScoreCalculator.score(perfect).total == 100, "Perfect day scores 100")

print("\n✅ \(passes) checks passed, ❌ \(failures) failed")
exit(failures == 0 ? 0 : 1)
