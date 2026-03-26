//
//  SceneDelegate.swift
//  Maple Habit
//
//  Created by Nodirbek Khudoyberdiev on 09/03/26.
//

import UIKit
import SwiftUI
import UserNotifications

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?
    private var paywallTimer: Timer?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = (scene as? UIWindowScene) else { return }

        // MARK: - Window & Coordinator
        window = UIWindow(windowScene: windowScene)
        let coordinator = AppCoordinator.shared
        let navController = UINavigationController()
        navController.setNavigationBarHidden(true, animated: false)
        coordinator.set(navController: navController)
        coordinator.openLaunch()
        window?.overrideUserInterfaceStyle = .light
        window?.rootViewController = navController
        window?.makeKeyAndVisible()

        // MARK: - Track app launch time
        AppLaunchManager.saveLaunchIfNeeded()

        // MARK: - Request push notification permission & schedule
        requestPushPermissionAndSchedule()

        // MARK: - Show paywall immediately if 12+ minutes passed
        showPaywallIfNeeded()

        // MARK: - Start timer for in-app paywall
        startPaywallTimer()
    }

    // MARK: - Push Notification
    private func requestPushPermissionAndSchedule() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                self.scheduleOfferNotification()
            } else {
                print("Push permission denied: \(String(describing: error))")
            }
        }
    }

    private func scheduleOfferNotification() {
        guard !UserDefaultsStore.pushSent else { return }
        UserDefaultsStore.pushSent = true
        let content = UNMutableNotificationContent()
        content.title = "🔥 Flash Sale!"
        content.body = "Your 80% discount is waiting. Don’t miss it!"
        content.sound = .default

        // Trigger after 12 minutes
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 12 * 60, repeats: false)

        let request = UNNotificationRequest(
            identifier: "offer_paywall",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Failed to schedule notification: \(error)")
            }
        }
    }

    // MARK: - Show paywall logic
    private func showPaywallIfNeeded() {
        let minutesSinceLaunch = AppLaunchManager.minutesSinceLaunch()
        guard minutesSinceLaunch >= 12 else { return }
        presentPaywall()
    }

    private func startPaywallTimer() {
        // Only start timer if paywall hasn't been shown
        guard !UserDefaults.standard.bool(forKey: "offerShown") else { return }

        paywallTimer?.invalidate()
        paywallTimer = Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { [weak self] _ in
            guard let self = self else { return }

            let minutesSinceLaunch = AppLaunchManager.minutesSinceLaunch()
            if minutesSinceLaunch >= 12 {
                self.presentPaywall()
                self.paywallTimer?.invalidate()
            }
        }
    }

    private func presentPaywall() {
        guard !UserDefaults.standard.bool(forKey: "offerShown") else { return }
        UserDefaults.standard.set(true, forKey: "offerShown")

        DispatchQueue.main.async {
            let paywallVC = UIHostingController(rootView: OfferPaywallView())
            paywallVC.modalPresentationStyle = .fullScreen
            self.window?.rootViewController?.present(paywallVC, animated: true)
        }
    }
}
