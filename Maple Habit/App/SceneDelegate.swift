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
        let viewModel = HabitListViewModel()
        let controller = UIHostingController(rootView: ContentView(viewModel: viewModel))
        let navController = UINavigationController(rootViewController: controller)
        navController.setNavigationBarHidden(true, animated: false)
        window?.overrideUserInterfaceStyle = .light
        window?.rootViewController = navController
        window?.makeKeyAndVisible()
    }

}
