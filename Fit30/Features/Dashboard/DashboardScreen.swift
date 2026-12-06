//
//  DashboardScreen.swift
//  Fit30
//
//  Today at a glance: rings, daily score, workout, meals, water, sleep,
//  streak, recommendation and motivation.
//

import SwiftUI

struct DashboardScreen: View {
    @Environment(AppContainer.self) private var container

    var body: some View {
        @Bindable var container = container
        NavigationStack(path: $container.dashboardPath) {
            DashboardView(viewModel: DashboardViewModel(container: container))
                .navigationDestination(for: DashboardRoute.self) { route in
                    switch route {
                    case .water: WaterTrackerScreen()
                    case .sleep: SleepTrackerScreen()
                    case .calendar: CalendarScreen()
                    case .analytics: AnalyticsScreen()
                    case .achievements: AchievementsScreen()
                    case .workoutDay(let day): WorkoutDayScreen(dayNumber: day)
                    }
                }
        }
    }
}

struct DashboardView: View {
    @Environment(AppContainer.self) private var container
    @State private var viewModel: DashboardViewModel
    @State private var showMeasurement = false
    @State private var waterTap = 0

    init(viewModel: DashboardViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.l) {
                header
                if !viewModel.isProgramActive { programFinishedBanner }
                ringsCard
                statsGrid
                workoutCard
                mealsCard
                HStack(alignment: .top, spacing: Theme.Spacing.s) {
                    waterCard
                    sleepCard
                }
                if let recommendation = viewModel.topRecommendation {
                    recommendationCard(recommendation)
                }
                levelCard
                quoteCard
            }
            .padding(.horizontal)
            .padding(.bottom, Theme.Spacing.xxl)
        }
        .fit30ScreenBackground()
        .navigationTitle("Today")
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                NavigationLink(value: DashboardRoute.calendar) {
                    Image(systemName: "calendar")
                }
                .accessibilityLabel("Calendar")
                NavigationLink(value: DashboardRoute.analytics) {
                    Image(systemName: "chart.bar.xaxis")
                }
                .accessibilityLabel("Analytics")
            }
        }
        .sheet(isPresented: $showMeasurement) { MeasurementEntrySheet() }
        .sensoryFeedback(.impact(weight: .light), trigger: waterTap)
        .task { viewModel.load() }
        .refreshable {
            await container.refreshHealth()
            viewModel.load()
        }
        .onChange(of: container.dataVersion) { _, _ in viewModel.load() }
    }

    // MARK: Sections

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide)).uppercased())
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Text(viewModel.greeting)
                    .font(.title2.bold())
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 6) {
                TagChip(text: "Day \(viewModel.dayNumber)/\(WorkoutProgramService.totalDays)", symbol: "calendar")
                TagChip(text: "\(viewModel.streak) day streak", symbol: "flame.fill", tint: Fit30Palette.danger)
            }
        }
        .padding(.top, Theme.Spacing.xs)
        .accessibilityElement(children: .combine)
    }

    private var programFinishedBanner: some View {
        SafetyBanner(
            kind: .info,
            title: "Program window ended",
            message: "Your 30 days are complete or haven't started. Set a new start date in Profile to run another cycle with heavier weights."
        )
    }

    private var ringsCard: some View {
        VStack(spacing: Theme.Spacing.m) {
            HStack(spacing: Theme.Spacing.l) {
                ActivityRingsView(rings: viewModel.rings, lineWidth: 14, spacing: 3) {
                    VStack(spacing: 0) {
                        Text("\(viewModel.score.total)")
                            .font(.title.bold().monospacedDigit())
                            .contentTransition(.numericText())
                        Text("SCORE")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: 190)

                VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                    ForEach(viewModel.rings) { ring in
                        RingLegendRow(ring: ring)
                    }
                }
            }

            Divider().overlay(Color.white.opacity(0.08))

            HStack {
                Label(viewModel.score.grade, systemImage: "sparkles")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.accent)
                Spacer()
                Text("Program \(Int((viewModel.programCompletion * 100).rounded()))% complete")
                    .font(.footnote.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            ProgressBar(progress: viewModel.programCompletion, tint: Theme.accent, height: 6)
        }
        .glassCard()
    }

    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: Theme.Spacing.s), GridItem(.flexible(), spacing: Theme.Spacing.s)], spacing: Theme.Spacing.s) {
            Button { showMeasurement = true } label: {
                StatTile(
                    title: "Current Weight",
                    value: viewModel.currentWeightKg.formatted(decimals: 1),
                    unit: "kg",
                    symbol: "scalemass.fill",
                    caption: "−\(max(viewModel.startWeightKg - viewModel.currentWeightKg, 0).formatted(decimals: 1)) kg · tap to log"
                )
            }
            .buttonStyle(.plain)
            StatTile(
                title: "Goal Weight",
                value: viewModel.goalWeightKg.formatted(decimals: 1),
                unit: "kg",
                symbol: "target",
                tint: Fit30Palette.steps,
                caption: "\(Int((viewModel.weightGoalProgress * 100).rounded()))% of the way"
            )
            StatTile(
                title: "Calories Remaining",
                value: viewModel.caloriesRemaining.formatted(),
                unit: "kcal",
                symbol: "flame.fill",
                tint: Fit30Palette.calories,
                caption: "Target \(viewModel.calorieTarget.formatted())"
            )
            StatTile(
                title: "Protein Remaining",
                value: "\(viewModel.proteinRemaining)",
                unit: "g",
                symbol: "bolt.fill",
                tint: Fit30Palette.protein,
                caption: "Target \(viewModel.proteinTarget) g"
            )
        }
    }

    @ViewBuilder
    private var workoutCard: some View {
        if let workout = viewModel.workout {
            VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                HStack {
                    Image(systemName: workout.focus.symbol)
                        .font(.title2)
                        .foregroundStyle(.white)
                        .frame(width: 52, height: 52)
                        .background(Theme.color(for: workout.focus).gradient, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Today's Workout")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                        Text(workout.focus.title)
                            .font(.title3.bold())
                        Text(workout.focus.subtitle)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    if viewModel.workoutCompleted {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.title)
                            .foregroundStyle(Fit30Palette.success)
                            .accessibilityLabel("Completed")
                    }
                }

                HStack(spacing: Theme.Spacing.xs) {
                    TagChip(text: "\(workout.estimatedMinutes) min", symbol: "clock", tint: .white)
                    TagChip(text: "\(workout.estimatedCalories) kcal", symbol: "flame", tint: Fit30Palette.calories)
                    TagChip(text: workout.difficulty.displayName, symbol: "speedometer", tint: Theme.color(for: workout.difficulty))
                }

                ProgressBar(progress: viewModel.workoutProgress, tint: Theme.color(for: workout.focus))
                Text("\(viewModel.exercisesCompleted) of \(viewModel.exerciseTotal) exercises · Week \(workout.weekNumber)")
                    .font(.footnote.monospacedDigit())
                    .foregroundStyle(.secondary)

                Button {
                    viewModel.openWorkout()
                } label: {
                    Label(viewModel.workoutCompleted ? "Review Workout" : (viewModel.exercisesCompleted > 0 ? "Continue Workout" : "Start Workout"),
                          systemImage: viewModel.workoutCompleted ? "list.bullet" : "play.fill")
                }
                .buttonStyle(PrimaryButtonStyle(tint: Theme.color(for: workout.focus)))
            }
            .glassCard(tint: Theme.color(for: workout.focus))
        }
    }

    @ViewBuilder
    private var mealsCard: some View {
        if let plan = viewModel.mealPlan {
            VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                SectionHeader(title: "Today's Meals", subtitle: "\(plan.totals.calories.formatted()) kcal · \(Int(plan.totals.protein)) g protein planned", actionTitle: "Plan") {
                    viewModel.openNutrition()
                }
                ForEach(MealType.allCases.sorted()) { type in
                    let meal = plan[type]
                    let eaten = viewModel.eatenMealTypes.contains(type)
                    Button {
                        withAnimation(Theme.Motion.spring) { viewModel.toggleMeal(type) }
                    } label: {
                        HStack(spacing: Theme.Spacing.s) {
                            Image(systemName: eaten ? "checkmark.circle.fill" : "circle")
                                .font(.title3)
                                .foregroundStyle(eaten ? Fit30Palette.success : .secondary)
                                .contentTransition(.symbolEffect(.replace))
                            VStack(alignment: .leading, spacing: 1) {
                                Text(type.displayName.uppercased())
                                    .font(.caption2.weight(.bold))
                                    .foregroundStyle(Theme.color(for: type))
                                Text(meal.name)
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(.primary)
                                    .strikethrough(eaten, color: .secondary)
                                    .lineLimit(1)
                            }
                            Spacer()
                            Text("\(meal.calories) kcal")
                                .font(.footnote.monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(type.displayName): \(meal.name), \(meal.calories) calories")
                    .accessibilityValue(eaten ? "Eaten" : "Not eaten")
                    .accessibilityHint("Double tap to toggle")
                    .sensoryFeedback(.success, trigger: eaten)
                }
            }
            .glassCard()
        }
    }

    private var waterCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            NavigationLink(value: DashboardRoute.water) {
                HStack {
                    Label("Water", systemImage: "drop.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Fit30Palette.water)
                    Spacer()
                    Image(systemName: "chevron.right").font(.caption).foregroundStyle(.secondary)
                }
            }
            .buttonStyle(.plain)

            HStack(alignment: .bottom, spacing: Theme.Spacing.s) {
                WaterBottleView(progress: min(viewModel.waterProgress, 1))
                    .frame(height: 86)
                VStack(alignment: .leading, spacing: 2) {
                    Text(Double(viewModel.metrics.waterMl).litersText)
                        .font(.title3.bold().monospacedDigit())
                        .contentTransition(.numericText())
                    Text("of \(Double(viewModel.metrics.waterGoalMl).litersText)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            HStack(spacing: 6) {
                ForEach([250, 500], id: \.self) { amount in
                    Button("+\(amount)") {
                        waterTap += 1
                        withAnimation(Theme.Motion.spring) { viewModel.addWater(amount) }
                    }
                    .buttonStyle(PillButtonStyle(tint: Fit30Palette.water))
                    .accessibilityLabel("Add \(amount) millilitres")
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(padding: Theme.Spacing.s, tint: Fit30Palette.water)
    }

    private var sleepCard: some View {
        NavigationLink(value: DashboardRoute.sleep) {
            VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                HStack {
                    Label("Sleep", systemImage: "moon.zzz.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Fit30Palette.sleep)
                    Spacer()
                    Image(systemName: "chevron.right").font(.caption).foregroundStyle(.secondary)
                }
                if let sleep = viewModel.lastSleep {
                    ScoreGauge(score: sleep.score, tint: Fit30Palette.sleep, lineWidth: 8, label: "SCORE")
                        .frame(width: 86, height: 86)
                        .frame(maxWidth: .infinity)
                    Text(sleep.duration.hoursMinutesText)
                        .font(.subheadline.bold().monospacedDigit())
                    Text("Goal \(viewModel.metrics.sleepGoalHours.formatted(decimals: 2)) h")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    Image(systemName: "bed.double.fill")
                        .font(.system(size: 40))
                        .foregroundStyle(Fit30Palette.sleep.opacity(0.6))
                        .frame(maxWidth: .infinity, minHeight: 86)
                    Text("Log last night")
                        .font(.subheadline.bold())
                    Text("Goal 7.5–8 h")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassCard(padding: Theme.Spacing.s, tint: Fit30Palette.sleep)
        }
        .buttonStyle(.plain)
    }

    private func recommendationCard(_ recommendation: Recommendation) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Label(recommendation.title, systemImage: recommendation.symbol)
                .font(.headline)
                .foregroundStyle(Theme.accent)
            Text(recommendation.message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            ForEach(recommendation.bulletPoints.prefix(3), id: \.self) { point in
                Label(point, systemImage: "checkmark")
                    .font(.footnote)
                    .labelStyle(.titleAndIcon)
            }
            Button("All insights") { container.selectedTab = .progress }
                .font(.footnote.weight(.semibold))
                .padding(.top, 2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(tint: Theme.accent)
    }

    private var levelCard: some View {
        NavigationLink(value: DashboardRoute.achievements) {
            HStack(spacing: Theme.Spacing.m) {
                ZStack {
                    ProgressRing(progress: viewModel.level.progress, color: Fit30Palette.carbs, lineWidth: 7)
                    Text("\(viewModel.level.level)")
                        .font(.title3.bold().monospacedDigit())
                }
                .frame(width: 58, height: 58)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Level \(viewModel.level.level) · \(viewModel.level.title)")
                        .font(.headline)
                    Text("\(viewModel.level.totalXP.formatted()) XP · \(viewModel.level.xpForNextLevel - viewModel.level.xpIntoLevel) XP to next level")
                        .font(.footnote.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "trophy.fill")
                    .foregroundStyle(Fit30Palette.carbs)
            }
            .glassCard()
        }
        .buttonStyle(.plain)
    }

    private var quoteCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Image(systemName: "quote.opening")
                .font(.title2)
                .foregroundStyle(Theme.accent)
            Text(viewModel.quote.text)
                .font(.title3.weight(.semibold))
                .fixedSize(horizontal: false, vertical: true)
            Text("— \(viewModel.quote.author)")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(tint: Fit30Palette.orangeLight)
        .accessibilityElement(children: .combine)
    }
}

#Preview("Dashboard") {
    DashboardScreen()
        .environment(AppContainer.preview())
        .preferredColorScheme(.dark)
}
