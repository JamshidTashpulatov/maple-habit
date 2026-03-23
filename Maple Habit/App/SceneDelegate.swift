//
//  SceneDelegate.swift
//  Maple Habit
//
//  Created by Nodirbek Khudoyberdiev on 09/03/26.
//


import UIKit
import SwiftUI

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = (scene as? UIWindowScene) else { return }
        window = UIWindow(windowScene: windowScene)
        let coordinator = AppCoordinator.shared
        let navController = UINavigationController()
        navController.setNavigationBarHidden(true, animated: false)
        coordinator.set(navController: navController)
        coordinator.openLaunch()
        window?.overrideUserInterfaceStyle = .light
        window?.rootViewController = navController
        window?.makeKeyAndVisible()
    }

}
