//
//  LaunchViewModel.swift
//  Maple Habit
//
//  Created by Nodirbek Khudoyberdiev on 23/03/26.
//

import Foundation
import Combine
import FirebaseRemoteConfig
import Firebase

class LaunchViewModel: ObservableObject {
    
    let subsManager = SubscriptionManager.shared
    
    func onAppear(){
        Task { @MainActor in
            await setupRemoteConfig()
            let isSubscribed = await subsManager.fetchSubscriptionStatus()
            UserDefaultsStore.isSubscribed = isSubscribed

            if !isSubscribed {
                await subsManager.fetchProducts()
            }
            AppCoordinator.shared.start()
        }
    }
    
    private func setupRemoteConfig() async {
        let remoteConfig = RemoteConfig.remoteConfig()
        let settings = RemoteConfigSettings()
        settings.minimumFetchInterval = 0
        remoteConfig.configSettings = settings
        remoteConfig.setDefaults(fromPlist: "remote_config_defaults")
        
        do {
            try await remoteConfig.fetchAndActivate()
            
            if let jsonDict = remoteConfig.configValue(forKey: "subscriptions").jsonValue as? [String: Any],
               let subs = jsonDict["subscriptions"] as? [String] {
                AppConstants.inAppSubscriptions = subs
            }
            
            
            let configValue = remoteConfig.configValue(forKey: "config").stringValue
            if let data = configValue.data(using: .utf8) {
                do {
                    let config = try JSONDecoder().decode(AppConfig.self, from: data)
                    AppConstants.freeLimit = config.freeLimit
                    AppConstants.closeDelay = config.closeDelay
                    AppConstants.apiKey = config.apiKey
                    AppConstants.touURL = config.termsOfUse
                    AppConstants.ppURL = config.privacyPolicy
                    AppConstants.appURL = config.shareURL
                    AppConstants.contactMail = config.contactMail
                } catch {
                    print("❌ Failed to decode appConfig:", error)
                }
            }
            
        } catch {
            print("Remote Config fetch failed: \(error.localizedDescription)")
        }
    }
    
}
