//
//  AchievementsScreen.swift
//  Fit30
//
//  Levels, XP, streaks and badges.
//

import SwiftUI
import Observation

@MainActor
@Observable
final class AchievementsViewModel {
    private let container: AppContainer

    private(set) var context = ProgressContext()
    private(set) var level = LevelSystem.level(forXP: 0)
    private(set) var unlocked: [String: Date] = [:]

    init(container: AppContainer) {
        self.container = container
    }

    func load() {
        context = container.progressContext()
        level = container.levelInfo(for: context)
        unlocked = Dictionary(
            container.achievementRepository.unlocked().map { ($0.achievementID, $0.unlockedAt) },
            uniquingKeysWith: { first, _ in first }
        )
    }

    var badges: [AchievementDefinition] { AchievementCatalog.all }

    var unlockedCount: Int { badges.filter { unlocked[$0.id] != nil }.count }

    func progress(of badge: AchievementDefinition) -> Double {
        unlocked[badge.id] != nil ? 1 : AchievementEvaluator.progress(of: badge, context: context, level: level.level)
    }

    var xpBreakdown: [(title: String, symbol: String, xp: Int)] {
        [
            ("Workouts", "dumbbell.fill", context.workoutsCompleted * XPRules.workoutCompleted),
            ("Exercises", "figure.strengthtraining.traditional", context.exercisesCompleted * XPRules.exerciseCompleted),
            ("Meals", "fork.knife", context.mealsEaten * XPRules.mealEaten),
            ("Water goals", "drop.fill", context.waterGoalDays * XPRules.waterGoalDay),
            ("Sleep goals", "moon.zzz.fill", context.sleepGoalDays * XPRules.sleepGoalDay),
            ("Measurements", "ruler.fill", context.measurementsLogged * XPRules.measurementLogged),
            ("Photos", "camera.fill", context.photosAdded * XPRules.photoAdded),
            ("Perfect days", "sparkles", context.perfectDays * XPRules.perfectDay),
            ("Badges", "medal.fill", context.achievementXP)
        ]
    }
}

struct AchievementsScreen: View {
    @Environment(AppContainer.self) private var container

    var body: some View {
        AchievementsView(viewModel: AchievementsViewModel(container: container))
    }
}

struct AchievementsView: View {
    @Environment(AppContainer.self) private var container
    @State private var viewModel: AchievementsViewModel
    @State private var selected: AchievementDefinition?

    init(viewModel: AchievementsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.l) {
                levelCard
                streakRow
                badgeGrid
                xpCard
            }
            .padding(.horizontal)
            .padding(.bottom, Theme.Spacing.xxl)
        }
        .fit30ScreenBackground()
        .navigationTitle("Achievements")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $selected) { badge in
            BadgeDetailSheet(
                badge: badge,
                progress: viewModel.progress(of: badge),
                unlockedAt: viewModel.unlocked[badge.id]
            )
            .presentationDetents([.medium])
        }
        .task { viewModel.load() }
        .onChange(of: container.dataVersion) { _, _ in viewModel.load() }
    }

    private var levelCard: some View {
        VStack(spacing: Theme.Spacing.m) {
            ZStack {
                ProgressRing(progress: viewModel.level.progress, color: Fit30Palette.carbs, lineWidth: 14)
                VStack(spacing: 2) {
                    Text("LEVEL")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.secondary)
                    Text("\(viewModel.level.level)")
                        .font(.system(.largeTitle, design: .rounded).bold().monospacedDigit())
                    Text(viewModel.level.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Fit30Palette.carbs)
                }
            }
            .frame(width: 170, height: 170)

            Text("\(viewModel.level.totalXP.formatted()) XP")
                .font(.title2.bold().monospacedDigit())
            Text("\(viewModel.level.xpIntoLevel) / \(viewModel.level.xpForNextLevel) XP to level \(viewModel.level.level + 1)")
                .font(.footnote.monospacedDigit())
                .foregroundStyle(.secondary)
            ProgressBar(progress: viewModel.level.progress, tint: Fit30Palette.carbs)
        }
        .frame(maxWidth: .infinity)
        .glassCard(tint: Fit30Palette.carbs)
        .accessibilityElement(children: .combine)
    }

    private var streakRow: some View {
        HStack(spacing: Theme.Spacing.s) {
            StatTile(title: "Current Streak", value: "\(viewModel.context.currentStreak)", unit: "days", symbol: "flame.fill", tint: Fit30Palette.danger)
            StatTile(title: "Longest Streak", value: "\(viewModel.context.longestStreak)", unit: "days", symbol: "flame.circle.fill", tint: Theme.accent)
            StatTile(title: "Badges", value: "\(viewModel.unlockedCount)", unit: "/\(viewModel.badges.count)", symbol: "medal.fill", tint: Fit30Palette.carbs)
        }
    }

    private var badgeGrid: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            SectionHeader(title: "Badges", subtitle: "Tap a badge for details")
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: Theme.Spacing.s)], spacing: Theme.Spacing.s) {
                ForEach(viewModel.badges) { badge in
                    Button {
                        selected = badge
                    } label: {
                        BadgeView(badge: badge, progress: viewModel.progress(of: badge), isUnlocked: viewModel.unlocked[badge.id] != nil)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var xpCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            SectionHeader(title: "How you earned XP")
            ForEach(viewModel.xpBreakdown, id: \.title) { item in
                HStack {
                    Label(item.title, systemImage: item.symbol)
                        .font(.subheadline)
                    Spacer()
                    Text("\(item.xp) XP")
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(item.xp > 0 ? Fit30Palette.carbs : .secondary)
                }
            }
            Divider()
            Text("Workout +\(XPRules.workoutCompleted) · Meal +\(XPRules.mealEaten) · Water goal +\(XPRules.waterGoalDay) · Sleep goal +\(XPRules.sleepGoalDay) · Photo +\(XPRules.photoAdded)")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .glassCard()
    }
}

struct BadgeView: View {
    let badge: AchievementDefinition
    let progress: Double
    let isUnlocked: Bool

    private var tint: Color { Color(hex: badge.tier.colorHex) }

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            ZStack {
                if isUnlocked {
                    Circle()
                        .fill(
                            RadialGradient(colors: [tint, tint.opacity(0.35)], center: .topLeading, startRadius: 2, endRadius: 60)
                        )
                        .shadow(color: tint.opacity(0.5), radius: 8)
                } else {
                    ProgressRing(progress: progress, color: tint.opacity(0.8), lineWidth: 5)
                }
                Image(systemName: badge.symbol)
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(isUnlocked ? .black.opacity(0.8) : .secondary)
            }
            .frame(width: 64, height: 64)
            Text(badge.title)
                .font(.caption.weight(.semibold))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .foregroundStyle(isUnlocked ? .primary : .secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 120)
        .glassCard(padding: Theme.Spacing.xs, cornerRadius: Theme.Radius.medium, tint: isUnlocked ? tint : nil)
        .opacity(isUnlocked ? 1 : 0.8)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(badge.title), \(isUnlocked ? "unlocked" : "\(Int(progress * 100)) percent")")
    }
}

struct BadgeDetailSheet: View {
    let badge: AchievementDefinition
    let progress: Double
    let unlockedAt: Date?

    var body: some View {
        VStack(spacing: Theme.Spacing.m) {
            BadgeView(badge: badge, progress: progress, isUnlocked: unlockedAt != nil)
                .frame(width: 140)
            Text(badge.title)
                .font(.title2.bold())
            Text(badge.detail)
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            TagChip(text: "\(badge.tier.rawValue.capitalized) · +\(badge.xpReward) XP", symbol: "medal.fill", tint: Color(hex: badge.tier.colorHex))
            if let unlockedAt {
                Label("Unlocked \(unlockedAt.formatted(date: .abbreviated, time: .omitted))", systemImage: "checkmark.seal.fill")
                    .foregroundStyle(Fit30Palette.success)
            } else {
                ProgressBar(progress: progress, tint: Color(hex: badge.tier.colorHex))
                    .padding(.horizontal, Theme.Spacing.xl)
                Text("\(Int((progress * 100).rounded()))% complete")
                    .font(.footnote.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.screenBackground)
    }
}

#Preview("Achievements") {
    NavigationStack { AchievementsScreen() }
        .environment(AppContainer.preview())
        .preferredColorScheme(.dark)
}
