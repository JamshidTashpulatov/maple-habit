//
//  UINavigationExtension.swift
//  Maple Habit
//
//  Created by Nodirbek Khudoyberdiev on 09/03/26.
//


import UIKit
import SwiftUI

extension UINavigationController: @retroactive UIGestureRecognizerDelegate {
    override open func viewDidLoad() {
        super.viewDidLoad()
        interactivePopGestureRecognizer?.delegate = self
    }

    public func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        return viewControllers.count > 1
    }
    
}


extension UINavigationController {
    func push(_ view: some View){
        let controller = UIHostingController(rootView: view)
        pushViewController(controller, animated: true)
    }
    
    func set(_ view: some View, animated: Bool = true){
        let controller = UIHostingController(rootView: view)
        setViewControllers([controller], animated: animated)
    }
}

extension UINavigationController {
    
    func present(_ view: some View){
        let controller = UIHostingController(rootView: view)
        present(controller, animated: true)
    }
    
    func presentFullScreen(_ view: some View){
        let controller = UIHostingController(rootView: view)
        controller.modalPresentationStyle = .fullScreen
        present(controller, animated: true)
    }
}
