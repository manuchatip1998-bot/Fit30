//
//  AppContainer.swift
//  Fit30
//
//  Composition root (dependency injection). Owns the SwiftData container,
//  repositories and services, and exposes the few cross-feature operations
//  (logging water, refreshing widgets, evaluating achievements…).
//  Injected into the view hierarchy with `.environment(container)`.
//

import Foundation
import Observation
import SwiftData
#if canImport(WidgetKit)
import WidgetKit
#endif

enum AppTab: String, Hashable, CaseIterable, Sendable {
    case dashboard, workout, nutrition, progress, profile
}

enum DashboardRoute: Hashable, Sendable {
    case water
    case sleep
    case calendar
    case analytics
    case achievements
    case workoutDay(Int)
}

@MainActor
@Observable
final class AppContainer {
    // MARK: Infrastructure
    @ObservationIgnored let modelContainer: ModelContainer
    @ObservationIgnored let isUsingFallbackStore: Bool

    // MARK: Repositories
    @ObservationIgnored let profileRepository: any ProfileRepository
    @ObservationIgnored let workoutRepository: any WorkoutLogRepository
    @ObservationIgnored let mealRepository: any MealLogRepository
    @ObservationIgnored let waterRepository: any WaterRepository
    @ObservationIgnored let sleepRepository: any SleepRepository
    @ObservationIgnored let measurementRepository: any MeasurementRepository
    @ObservationIgnored let achievementRepository: any AchievementRepository

    // MARK: Services
    @ObservationIgnored let programService: WorkoutProgramService
    @ObservationIgnored let mealPlanService: MealPlanService
    @ObservationIgnored let injurySafety: InjurySafetyService
    @ObservationIgnored let g6pdSafety: G6PDSafetyService
    @ObservationIgnored let recommendationEngine: SmartRecommendationEngine
    @ObservationIgnored let health: any HealthKitServicing
    @ObservationIgnored let notifications: any NotificationScheduling
    @ObservationIgnored let haptics: HapticsService
    @ObservationIgnored let connectivity: PhoneConnectivityService

    // MARK: Shared UI state
    var selectedTab: AppTab = .dashboard
    var dashboardPath: [DashboardRoute] = []
    var celebration: Celebration?
    /// Incremented after every write so screens can refresh (`.onChange(of:)`).
    private(set) var dataVersion = 0
    /// Latest Apple Health readings for today.
    var healthToday = HealthSnapshot()

    init(
        modelContainer: ModelContainer,
        isUsingFallbackStore: Bool = false,
        health: any HealthKitServicing,
        notifications: any NotificationScheduling
    ) {
        self.modelContainer = modelContainer
        self.isUsingFallbackStore = isUsingFallbackStore
        let context = modelContainer.mainContext
        context.autosaveEnabled = true

        profileRepository = SwiftDataProfileRepository(context: context)
        workoutRepository = SwiftDataWorkoutLogRepository(context: context)
        mealRepository = SwiftDataMealLogRepository(context: context)
        waterRepository = SwiftDataWaterRepository(context: context)
        sleepRepository = SwiftDataSleepRepository(context: context)
        measurementRepository = SwiftDataMeasurementRepository(context: context)
        achievementRepository = SwiftDataAchievementRepository(context: context)

        injurySafety = InjurySafetyService()
        g6pdSafety = G6PDSafetyService()
        programService = WorkoutProgramService(safety: injurySafety)
        mealPlanService = MealPlanService(safety: g6pdSafety)
        recommendationEngine = SmartRecommendationEngine()
        self.health = health
        self.notifications = notifications
        haptics = HapticsService()
        connectivity = PhoneConnectivityService()

        connectivity.onWaterReceived = { [weak self] amount, date in
            self?.addWater(amount, at: date, source: "watch")
        }
        connectivity.onWorkoutSummary = { [weak self] summary in
            self?.applyWatchWorkout(summary)
        }
        connectivity.onSnapshotRequested = { [weak self] in
            self?.refreshSharedSnapshot()
        }
    }

    // MARK: Factories

    static func live() -> AppContainer {
        let (container, isFallback) = PersistenceController.makeContainerOrFallback()
        let app = AppContainer(
            modelContainer: container,
            isUsingFallbackStore: isFallback,
            health: HealthKitService(),
            notifications: NotificationService()
        )
        app.connectivity.activate()
        return app
    }

    /// In-memory container seeded with two weeks of realistic data.
    static func preview(seeded: Bool = true) -> AppContainer {
        let container = (try? PersistenceController.makeContainer(inMemory: true))
            ?? PersistenceController.makeContainerOrFallback().container
        let app = AppContainer(modelContainer: container, health: MockHealthKitService(), notifications: PreviewNotificationService())
        if seeded { SampleData.seed(into: app) }
        app.healthToday = HealthSnapshot(steps: 6_420, activeEnergyKcal: 412, latestHeartRate: 78, restingHeartRate: 64)
        return app
    }

    // MARK: Profile & program

    var profile: UserProfile { profileRepository.profile() }

    var programOptions: WorkoutProgramService.Options {
        let profile = profile
        return WorkoutProgramService.Options(
            bodyWeightKg: profile.currentWeightKg,
            kneePainMode: profile.kneePainMode,
            equipment: profile.equipment,
            conditions: profile.medicalConditions
        )
    }

    var todayDayNumber: Int {
        programService.currentDayNumber(startDate: profile.programStartDate)
    }

    /// `true` when today falls inside the 30-day program.
    var isProgramActive: Bool {
        programService.dayNumber(for: .now, startDate: profile.programStartDate) != nil
    }

    func workoutDay(_ number: Int) -> WorkoutDay {
        programService.day(number, startDate: profile.programStartDate, options: programOptions)
    }

    func date(forDay day: Int) -> Date {
        programService.date(forDay: day, startDate: profile.programStartDate)
    }

    /// The meal plan for a program day with any swaps the user made applied.
    func mealPlan(forDay day: Int) -> DailyMealPlan? {
        guard var plan = mealPlanService.plan(forDay: day) else { return nil }
        let date = date(forDay: day)
        for log in mealRepository.logs(on: date) where log.isSwapped {
            if let meal = mealPlanService.meal(id: log.mealID) ?? MealLibrary.meal(id: log.mealID) {
                plan[log.mealType] = meal
            }
        }
        return plan
    }

    // MARK: Change tracking

    func notifyDataChanged() {
        dataVersion &+= 1
        refreshSharedSnapshot()
    }

    // MARK: Water

    func addWater(_ amountMl: Int, at date: Date = .now, source: String = "app") {
        guard amountMl > 0 else { return }
        let before = waterRepository.total(on: date)
        waterRepository.add(amountMl, at: date, source: source)
        let after = before + amountMl
        if profile.healthKitEnabled {
            let health = health
            Task { try? await health.saveWater(ml: amountMl, date: date) }
        }
        let goal = profile.waterGoalMl
        if before < goal, after >= goal, Calendar.current.isDateInToday(date) {
            celebrate(Celebration(title: "Water goal reached!", message: "\(Double(goal).litersText) today. Your body thanks you.", symbol: "drop.fill"))
        }
        notifyDataChanged()
        evaluateProgress()
    }

    /// Imports water logged from interactive widgets while the app was closed.
    func ingestPendingWidgetWater() {
        let pending = SharedStore.drainPendingWater()
        guard !pending.isEmpty else { return }
        for entry in pending {
            waterRepository.add(entry.amountMl, at: entry.date, source: entry.source)
        }
        notifyDataChanged()
    }

    // MARK: Watch

    private func applyWatchWorkout(_ summary: WatchWorkoutSummary) {
        let day = summary.dayNumber ?? programService.dayNumber(for: summary.startDate, startDate: profile.programStartDate)
        guard let day, let log = workoutRepository.log(forDay: day) else { return }
        if log.averageHeartRate == nil { log.averageHeartRate = summary.averageHeartRate }
        if log.caloriesBurned == 0 { log.caloriesBurned = Int(summary.activeCalories) }
        workoutRepository.save()
        notifyDataChanged()
    }

    // MARK: Daily metrics

    func dailyMetrics(for date: Date, steps: Int? = nil) -> DailyMetrics {
        let profile = profile
        let day = programService.dayNumber(for: date, startDate: profile.programStartDate)
        let workoutLog = day.flatMap { workoutRepository.log(forDay: $0) }
        let meals = mealRepository.logs(on: date).filter(\.isEaten)
        let sleep = sleepRepository.entry(forWakeDay: date)
        let isToday = Calendar.current.isDateInToday(date)
        return DailyMetrics(
            exerciseCompletion: workoutLog?.completionRatio ?? 0,
            workoutCompleted: workoutLog?.isCompleted ?? false,
            mealsEaten: meals.count,
            mealsPlanned: MealType.allCases.count,
            caloriesConsumed: meals.reduce(0) { $0 + $1.calories },
            calorieTarget: profile.effectiveCalorieTarget,
            proteinConsumed: meals.reduce(0) { $0 + $1.protein },
            proteinTarget: Double(profile.proteinTarget),
            waterMl: waterRepository.total(on: date),
            waterGoalMl: profile.waterGoalMl,
            sleepHours: sleep?.hours,
            sleepGoalHours: profile.sleepGoalHours,
            steps: steps ?? (isToday ? healthToday.steps : 0),
            stepGoal: profile.stepGoal
        )
    }

    func completedWorkoutDays() -> Set<Date> {
        Set(workoutRepository.allLogs().filter(\.isCompleted).map(\.date))
    }

    var currentStreak: Int { StreakCalculator.currentStreak(completedDays: completedWorkoutDays()) }

    // MARK: Gamification

    func progressContext() -> ProgressContext {
        let profile = profile
        let logs = workoutRepository.allLogs()
        let completedDays = Set(logs.filter(\.isCompleted).map(\.date))
        let start = profile.programStartDate
        let interval = DateInterval(start: min(start, .now.adding(days: -60)), end: Date.now.endOfDay)
        let waterTotals = waterRepository.dailyTotals(in: interval)
        let sleepEntries = sleepRepository.entries(in: interval)
        let meals = mealRepository.logs(in: interval).filter(\.isEaten)
        let unlocked = achievementRepository.unlockedIDs()

        let programDays = (1...WorkoutProgramService.totalDays).map { date(forDay: $0) }.filter { $0 <= .now }
        let perfectDays = programDays.filter { DailyScoreCalculator.score(dailyMetrics(for: $0, steps: 0)).total >= 90 }.count

        return ProgressContext(
            workoutsCompleted: logs.filter(\.isCompleted).count,
            exercisesCompleted: logs.reduce(0) { $0 + $1.completedExerciseCount },
            currentStreak: StreakCalculator.currentStreak(completedDays: completedDays),
            longestStreak: StreakCalculator.longestStreak(completedDays: completedDays),
            waterGoalDays: waterTotals.values.filter { $0 >= profile.waterGoalMl }.count,
            sleepGoalDays: sleepEntries.filter { $0.hours >= profile.sleepGoalHours - 0.25 }.count,
            mealsEaten: meals.count,
            weightLostKg: profile.weightLostKg,
            measurementsLogged: measurementRepository.all().count,
            photosAdded: measurementRepository.photos().count,
            programDaysCompleted: logs.filter { $0.isCompleted && (1...WorkoutProgramService.totalDays).contains($0.dayNumber) }.count,
            perfectDays: perfectDays,
            achievementXP: AchievementCatalog.all.filter { unlocked.contains($0.id) }.reduce(0) { $0 + $1.xpReward }
        )
    }

    func levelInfo(for context: ProgressContext? = nil) -> LevelInfo {
        LevelSystem.level(forXP: LevelSystem.totalXP(for: context ?? progressContext()))
    }

    /// Unlocks newly earned achievements and celebrates level-ups.
    func evaluateProgress() {
        var context = progressContext()
        var level = levelInfo(for: context)
        let unlocked = AchievementEvaluator.newlyUnlocked(
            AchievementCatalog.all,
            context: context,
            level: level.level,
            alreadyUnlocked: achievementRepository.unlockedIDs()
        )
        for achievement in unlocked {
            achievementRepository.unlock(achievement.id, at: .now)
        }
        if !unlocked.isEmpty {
            context.achievementXP += unlocked.reduce(0) { $0 + $1.xpReward }
            level = levelInfo(for: context)
        }

        let profile = profile
        if level.level > profile.lastCelebratedLevel {
            profile.lastCelebratedLevel = level.level
            profileRepository.save()
            celebrate(Celebration(title: "Level \(level.level) — \(level.title)!", message: "You've earned \(level.totalXP) XP. Keep stacking wins.", symbol: "star.circle.fill"))
        } else if let first = unlocked.first {
            celebrate(Celebration(title: "Badge unlocked: \(first.title)", message: "\(first.detail) +\(first.xpReward) XP", symbol: first.symbol))
        }
    }

    func celebrate(_ celebration: Celebration) {
        haptics.play(.success)
        self.celebration = celebration
    }

    // MARK: Recommendations

    func recommendations() -> [Recommendation] {
        let profile = profile
        let week = DateInterval.lastDays(7)
        let weights = measurementRepository.all().compactMap { measurement in
            measurement.weightKg.map { WeightPoint(date: measurement.date, kg: $0) }
        }
        let meals = mealRepository.logs(in: week).filter(\.isEaten)
        let mealDays = Set(meals.map(\.date)).count
        let waterTotals = waterRepository.dailyTotals(in: week)
        let sleeps = sleepRepository.entries(in: week)
        let history = workoutRepository.performanceHistory(limit: 200)
        let painReports = history.filter { $0.feel == .pain && $0.date.days(until: .now) <= 14 }.count

        let input = RecommendationInput(
            today: .now,
            weights: weights,
            averageProtein7d: mealDays >= 3 ? meals.reduce(0) { $0 + $1.protein } / Double(mealDays) : nil,
            proteinTarget: Double(profile.proteinTarget),
            averageSteps7d: healthToday.steps > 0 ? healthToday.steps : nil,
            stepGoal: profile.stepGoal,
            averageWaterMl7d: waterTotals.count >= 3 ? waterTotals.values.reduce(0, +) / waterTotals.count : nil,
            waterGoalMl: profile.waterGoalMl,
            averageSleepHours7d: sleeps.count >= 3 ? sleeps.reduce(0) { $0 + $1.hours } / Double(sleeps.count) : nil,
            sleepGoalHours: profile.sleepGoalHours,
            exerciseHistory: history,
            currentCalorieAdjustment: profile.calorieAdjustment,
            recentPainReports: painReports
        )
        return recommendationEngine.recommendations(for: input)
    }

    func applyCalorieAdjustment(_ delta: Int) {
        let profile = profile
        profile.calorieAdjustment = max(profile.calorieAdjustment + delta, -recommendationEngine.maximumCalorieReduction)
        profile.updatedAt = .now
        profileRepository.save()
        notifyDataChanged()
    }

    // MARK: Health

    func refreshHealth() async {
        guard profile.healthKitEnabled, health.isAvailable else { return }
        healthToday = await health.todaySnapshot()
        if let weight = await health.latestWeight(),
           Calendar.current.isDateInToday(weight.date),
           abs(weight.kg - profile.currentWeightKg) > 0.05 {
            let profile = profile
            profile.currentWeightKg = weight.kg
            profileRepository.save()
        }
        refreshSharedSnapshot()
    }

    // MARK: Notifications

    func rescheduleNotifications() {
        let settings = profile.reminderSettings
        let title = workoutDay(todayDayNumber).focus.title
        let notifications = notifications
        Task { await notifications.reschedule(settings: settings, workoutTitle: title) }
    }

    // MARK: Widgets & Watch

    func makeSnapshot() -> Fit30Snapshot {
        let profile = profile
        let dayNumber = todayDayNumber
        let day = workoutDay(dayNumber)
        let log = workoutRepository.log(forDay: dayNumber)
        let metrics = dailyMetrics(for: .now)
        let completedProgramDays = workoutRepository.allLogs().filter(\.isCompleted).count
        return Fit30Snapshot(
            generatedAt: .now,
            dayNumber: dayNumber,
            totalDays: WorkoutProgramService.totalDays,
            workoutTitle: day.focus.title,
            workoutFocus: day.focus.shortTitle,
            workoutSymbol: day.focus.symbol,
            workoutCompleted: log?.isCompleted ?? false,
            exercisesCompleted: log?.completedExerciseCount ?? 0,
            exercisesTotal: day.exercises.count,
            programCompletion: min(Double(completedProgramDays) / Double(WorkoutProgramService.totalDays), 1),
            caloriesConsumed: metrics.caloriesConsumed,
            calorieTarget: profile.effectiveCalorieTarget,
            proteinConsumed: Int(metrics.proteinConsumed),
            proteinTarget: profile.proteinTarget,
            waterMl: metrics.waterMl,
            waterGoalMl: profile.waterGoalMl,
            streak: currentStreak,
            dailyScore: DailyScoreCalculator.score(metrics).total
        )
    }

    func refreshSharedSnapshot() {
        let snapshot = makeSnapshot()
        SharedStore.saveSnapshot(snapshot)
        #if canImport(WidgetKit)
        WidgetCenter.shared.reloadAllTimelines()
        #endif
        connectivity.send(snapshot)
    }

    // MARK: Deep links

    func handle(_ link: DeepLink) {
        switch link {
        case .dashboard:
            selectedTab = .dashboard
            dashboardPath = []
        case .workout:
            selectedTab = .workout
        case .nutrition:
            selectedTab = .nutrition
        case .progress:
            selectedTab = .progress
        case .profile:
            selectedTab = .profile
        case .water:
            selectedTab = .dashboard
            dashboardPath = [.water]
        case .sleep:
            selectedTab = .dashboard
            dashboardPath = [.sleep]
        }
    }

    func handle(url: URL) {
        if let link = DeepLink(url: url) { handle(link) }
    }
}

/// No-op notifications for previews and tests.
final class PreviewNotificationService: NotificationScheduling, @unchecked Sendable {
    func requestAuthorization() async -> Bool { true }
    func isAuthorized() async -> Bool { true }
    func reschedule(settings: ReminderSettings, workoutTitle: String?) async {}
    func removeAll() {}
}
