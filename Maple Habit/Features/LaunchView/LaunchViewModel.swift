//
//  LaunchViewModel.swift
//  Maple Habit
//
//  Created by Nodirbek Khudoyberdiev on 23/03/26.
//

import Foundation
import Combine

class LaunchViewModel: ObservableObject {
    
    let subsManager = SubscriptionManager.shared
    
    func onAppear(){
        Task {
            let isSubscribed = await subsManager.fetchSubscriptionStatus()
            UserDefaultsStore.isSubscribed = isSubscribed

            if !isSubscribed {
                await subsManager.fetchProducts()
            }
            AppCoordinator.shared.start()
        }
    }
    
}
