//
//  RepositoryTests.swift
//  Fit30Tests
//
//  SwiftData repositories against an in-memory store.
//

import Foundation
import Testing
@testable import Fit30

@MainActor
@Suite("SwiftData repositories")
struct RepositoryTests {
    @Test("Default profile matches the Fit30 brief")
    func defaultProfile() {
        let app = AppContainer.preview(seeded: false)
        let profile = app.profile
        #expect(profile.age == 28)
        #expect(profile.heightCm == 183)
        #expect(profile.startWeightKg == 95)
        #expect(profile.goalWeightKg == 75)
        #expect(profile.goalWaistCm == 90)
        #expect(profile.hasG6PD)
        #expect(profile.hasKneeInjury)
        #expect(profile.equipment.isSuperset(of: [.adjustableBench, .dumbbells, .pullUpBar, .yogaMat]))
        #expect(app.profile === profile, "Profile is a singleton")
    }

    @Test("Water entries add up per day")
    func water() {
        let app = AppContainer.preview(seeded: false)
        app.addWater(250)
        app.addWater(500)
        #expect(app.waterRepository.total(on: .now) == 750)
        let entry = app.waterRepository.entries(on: .now).first
        if let entry { app.waterRepository.delete(entry) }
        #expect(app.waterRepository.entries(on: .now).count == 1)
    }

    @Test("Workout log is created once per day and completes")
    func workoutLog() {
        let app = AppContainer.preview(seeded: false)
        let day = app.workoutDay(1)
        let log = app.workoutRepository.startOrResume(day: day, kneeMode: false)
        let again = app.workoutRepository.startOrResume(day: day, kneeMode: false)
        #expect(log === again)
        #expect(log.exercises.count == day.exercises.count)
        app.workoutRepository.complete(log, at: .now, calories: 300, averageHeartRate: nil)
        #expect(app.workoutRepository.log(forDay: 1)?.isCompleted == true)
    }

    @Test("Meal swaps are applied to the day's plan")
    func mealSwap() throws {
        let app = AppContainer.preview(seeded: false)
        let plan = try #require(app.mealPlan(forDay: 1))
        let replacement = try #require(app.mealPlanService.alternatives(for: plan.lunch).first)
        app.mealRepository.swap(to: replacement, plannedMealID: plan.lunch.id, dayNumber: 1, date: app.date(forDay: 1))
        #expect(app.mealPlan(forDay: 1)?.lunch.id == replacement.id)
        app.mealRepository.resetSwap(type: .lunch, date: app.date(forDay: 1))
        #expect(app.mealPlan(forDay: 1)?.lunch.id == plan.lunch.id)
    }

    @Test("Favourites toggle")
    func favourites() {
        let app = AppContainer.preview(seeded: false)
        #expect(app.mealRepository.toggleFavorite(mealID: "b_test"))
        #expect(app.mealRepository.favoriteMealIDs().contains("b_test"))
        #expect(!app.mealRepository.toggleFavorite(mealID: "b_test"))
    }

    @Test("Sleep upsert keeps one entry per wake day")
    func sleepUpsert() {
        let app = AppContainer.preview(seeded: false)
        let wake = Date.at(minutes: 6 * 60 + 30)
        app.sleepRepository.upsert(bedtime: wake.addingTimeInterval(-7 * 3600), wakeTime: wake, quality: 3, score: 70, source: "app")
        app.sleepRepository.upsert(bedtime: wake.addingTimeInterval(-8 * 3600), wakeTime: wake, quality: 4, score: 85, source: "app")
        #expect(app.sleepRepository.entries(in: .lastDays(2)).count == 1)
        #expect(app.sleepRepository.entry(forWakeDay: wake)?.score == 85)
    }

    @Test("Seeded preview data unlocks achievements and XP")
    func seededProgress() {
        let app = AppContainer.preview()
        let context = app.progressContext()
        #expect(context.workoutsCompleted >= 7)
        #expect(app.levelInfo(for: context).totalXP > 0)
        #expect(!app.achievementRepository.unlockedIDs().isEmpty)
    }

    @Test("Snapshot for widgets reflects today's data")
    func snapshot() {
        let app = AppContainer.preview(seeded: false)
        app.addWater(500)
        let snapshot = app.makeSnapshot()
        #expect(snapshot.waterMl == 500)
        #expect(snapshot.totalDays == 30)
        #expect(snapshot.calorieTarget == app.profile.effectiveCalorieTarget)
    }

    @Test("Deep links route to tabs")
    func deepLinks() throws {
        let app = AppContainer.preview(seeded: false)
        app.handle(url: try #require(URL(string: "fit30://water")))
        #expect(app.selectedTab == .dashboard)
        #expect(app.dashboardPath == [.water])
        app.handle(url: try #require(URL(string: "fit30://nutrition")))
        #expect(app.selectedTab == .nutrition)
    }
}
