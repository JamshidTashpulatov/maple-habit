//
//  AppCoordinator.swift
//  Maple Habit
//
//  Created by Nodirbek Khudoyberdiev on 23/03/26.
//

import UIKit
import SwiftUI


@MainActor
final class AppCoordinator {
    
    static let shared = AppCoordinator()
    
    private init(){
        
    }
    
    private(set) weak var navigationController: UINavigationController?
    
    func set(navController: UINavigationController) {
        self.navigationController = navController
    }
    
    func start(){
        let viewModel = HabitListViewModel()
        let view = ContentView(viewModel: viewModel)
        
        navigationController?.set(view)
    }
    
    func openLaunch(){
        let view = LaunchView()
        navigationController?.set(view)
    }
    
}

extension AppCoordinator {
    
    func present(_ controller: UIViewController){
        navigationController?.present(controller, animated: true)
    }
    
    func back(){
        navigationController?.popViewController(animated: true)
    }
    
    func popToRoot(){
        navigationController?.popToRootViewController(animated: true)
    }
    
    func pop(){
        navigationController?.popViewController(animated: true)
    }
    
    func dismiss(){
        navigationController?.dismiss(animated: true)
    }
}
