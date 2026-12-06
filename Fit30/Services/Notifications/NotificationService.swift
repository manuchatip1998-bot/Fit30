//
//  NotificationService.swift
//  Fit30
//
//  Local notifications: workout, meal, water, sleep and weekly review.
//  Water reminders include "+250 ml" / "+500 ml" quick actions.
//

import Foundation
import UserNotifications

enum NotificationIdentifiers {
    static let workoutPrefix = "fit30.workout"
    static let mealPrefix = "fit30.meal"
    static let waterPrefix = "fit30.water"
    static let sleepPrefix = "fit30.sleep"
    static let weeklyReview = "fit30.weekly-review"

    static let waterCategory = "FIT30_WATER"
    static let workoutCategory = "FIT30_WORKOUT"
    static let add250Action = "FIT30_ADD_250"
    static let add500Action = "FIT30_ADD_500"
    static let startWorkoutAction = "FIT30_START_WORKOUT"

    static let deepLinkKey = "deepLink"
}

protocol NotificationScheduling: AnyObject, Sendable {
    func requestAuthorization() async -> Bool
    func isAuthorized() async -> Bool
    func reschedule(settings: ReminderSettings, workoutTitle: String?) async
    func removeAll()
}

final class NotificationService: NotificationScheduling, @unchecked Sendable {
    private let center: UNUserNotificationCenter

    init(center: UNUserNotificationCenter = .current()) {
        self.center = center
        registerCategories()
    }

    func requestAuthorization() async -> Bool {
        do {
            return try await center.requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            Log.notifications.error("Authorization failed: \(error.localizedDescription, privacy: .public)")
            return false
        }
    }

    func isAuthorized() async -> Bool {
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral: return true
        default: return false
        }
    }

    func removeAll() {
        center.removeAllPendingNotificationRequests()
    }

    /// Replaces every Fit30 reminder with the given settings.
    func reschedule(settings: ReminderSettings, workoutTitle: String?) async {
        let pending = await center.pendingNotificationRequests()
        let ours = pending.map(\.identifier).filter { $0.hasPrefix("fit30.") }
        center.removePendingNotificationRequests(withIdentifiers: ours)

        guard await isAuthorized() else { return }

        var requests: [UNNotificationRequest] = []

        if settings.workoutEnabled {
            requests.append(
                request(
                    id: "\(NotificationIdentifiers.workoutPrefix).daily",
                    title: "Time to train 💪",
                    body: workoutTitle.map { "Today: \($0). Warm up, then crush it." } ?? "Your Fit30 workout is ready.",
                    minutes: settings.workoutMinutes,
                    category: NotificationIdentifiers.workoutCategory,
                    deepLink: .workout
                )
            )
        }

        if settings.mealsEnabled {
            for type in MealType.allCases {
                requests.append(
                    request(
                        id: "\(NotificationIdentifiers.mealPrefix).\(type.rawValue)",
                        title: "\(type.displayName) time",
                        body: mealBody(for: type),
                        minutes: type.defaultReminderMinutes,
                        deepLink: .nutrition
                    )
                )
            }
        }

        if settings.waterEnabled {
            let interval = max(settings.waterIntervalHours, 1) * 60
            var minutes = settings.waterStartMinutes
            var index = 0
            while minutes <= settings.waterEndMinutes, index < 12 {
                requests.append(
                    request(
                        id: "\(NotificationIdentifiers.waterPrefix).\(index)",
                        title: "Hydration check 💧",
                        body: "Time for a glass of water. Tap and hold to log it.",
                        minutes: minutes,
                        category: NotificationIdentifiers.waterCategory,
                        deepLink: .water
                    )
                )
                minutes += interval
                index += 1
            }
        }

        if settings.sleepEnabled {
            requests.append(
                request(
                    id: "\(NotificationIdentifiers.sleepPrefix).winddown",
                    title: "Wind down 🌙",
                    body: "Bedtime in 30 minutes. Screens off, lights low — aim for 7.5–8 hours.",
                    minutes: (settings.bedtimeMinutes - 30 + 1440) % 1440,
                    deepLink: .sleep
                )
            )
        }

        if settings.weeklyReviewEnabled {
            var components = DateComponents()
            components.weekday = 1 // Sunday
            components.hour = 19
            components.minute = 0
            let content = UNMutableNotificationContent()
            content.title = "Weekly review 📈"
            content.body = "Log your weight, waist and a progress photo to see this week's change."
            content.sound = .default
            content.userInfo = [NotificationIdentifiers.deepLinkKey: DeepLink.progress.rawValue]
            requests.append(
                UNNotificationRequest(
                    identifier: NotificationIdentifiers.weeklyReview,
                    content: content,
                    trigger: UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
                )
            )
        }

        for request in requests {
            do {
                try await center.add(request)
            } catch {
                Log.notifications.error("Scheduling \(request.identifier, privacy: .public) failed: \(error.localizedDescription, privacy: .public)")
            }
        }
    }

    // MARK: Helpers

    private func registerCategories() {
        let add250 = UNNotificationAction(identifier: NotificationIdentifiers.add250Action, title: "+250 ml", options: [])
        let add500 = UNNotificationAction(identifier: NotificationIdentifiers.add500Action, title: "+500 ml", options: [])
        let water = UNNotificationCategory(identifier: NotificationIdentifiers.waterCategory, actions: [add250, add500], intentIdentifiers: [])
        let start = UNNotificationAction(identifier: NotificationIdentifiers.startWorkoutAction, title: "Start Workout", options: [.foreground])
        let workout = UNNotificationCategory(identifier: NotificationIdentifiers.workoutCategory, actions: [start], intentIdentifiers: [])
        center.setNotificationCategories([water, workout])
    }

    private func request(
        id: String,
        title: String,
        body: String,
        minutes: Int,
        category: String? = nil,
        deepLink: DeepLink
    ) -> UNNotificationRequest {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.userInfo = [NotificationIdentifiers.deepLinkKey: deepLink.rawValue]
        if let category { content.categoryIdentifier = category }

        var components = DateComponents()
        components.hour = minutes / 60
        components.minute = minutes % 60
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        return UNNotificationRequest(identifier: id, content: content, trigger: trigger)
    }

    private func mealBody(for type: MealType) -> String {
        switch type {
        case .breakfast: "Start strong with a high-protein breakfast."
        case .lunch: "Lunch is ready in your plan — protein first."
        case .snack: "Snack time keeps cravings away. Check today's snack."
        case .dinner: "Dinner time. Hit your protein target before bed."
        }
    }
}
