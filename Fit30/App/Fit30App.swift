//
//  Fit30App.swift
//  Fit30
//
//  Fit30 — lose fat and build muscle in 30 days.
//

import SwiftUI
import SwiftData
import UserNotifications

@main
struct Fit30App: App {
    #if canImport(UIKit)
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    #endif
    @Environment(\.scenePhase) private var scenePhase
    @State private var container: AppContainer

    init() {
        let container = AppContainer.live()
        _container = State(initialValue: container)
        NotificationDelegate.shared.container = container
        UNUserNotificationCenter.current().delegate = NotificationDelegate.shared
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(container)
                .modelContainer(container.modelContainer)
                .preferredColorScheme(.dark)
                .tint(Theme.accent)
                .onOpenURL { container.handle(url: $0) }
                .task { await container.refreshHealth() }
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            container.ingestPendingWidgetWater()
            container.refreshSharedSnapshot()
            Task { await container.refreshHealth() }
        }
    }
}

#if canImport(UIKit)
import UIKit

final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        true
    }
}
#endif

/// Handles notification taps and the "+250 ml / +500 ml" water actions.
final class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate, @unchecked Sendable {
    static let shared = NotificationDelegate()

    @MainActor weak var container: AppContainer?

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound, .list]
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        let action = response.actionIdentifier
        let link = (response.notification.request.content.userInfo[NotificationIdentifiers.deepLinkKey] as? String)
            .flatMap(DeepLink.init(rawValue:))
        await MainActor.run {
            guard let container else { return }
            switch action {
            case NotificationIdentifiers.add250Action:
                container.addWater(250, source: "notification")
            case NotificationIdentifiers.add500Action:
                container.addWater(500, source: "notification")
            case NotificationIdentifiers.startWorkoutAction:
                container.handle(.workout)
            default:
                if let link { container.handle(link) }
            }
        }
    }
}
