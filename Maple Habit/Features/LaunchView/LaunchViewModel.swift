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

@MainActor
class LaunchViewModel: ObservableObject {
    
    let subsManager = SubscriptionManager.shared
    
    func onAppear(){
        Task { @MainActor in
            let start = Date()

            await withTaskGroup(of: Void.self) { group in
                group.addTask {
                    await self.setupRemoteConfig()
                    let isSubscribed = await self.subsManager.fetchSubscriptionStatus()
                    await MainActor.run { UserDefaultsStore.isSubscribed = isSubscribed }
                    if !isSubscribed {
                        await self.subsManager.fetchProducts()
                    }
                }
                group.addTask {
                    try? await Task.sleep(nanoseconds: 5_000_000_000)
                }
                await group.next()
                group.cancelAll()
            }

            let elapsed = Date().timeIntervalSince(start)
            let minDuration: TimeInterval = 1.5
            if elapsed < minDuration {
                try? await Task.sleep(nanoseconds: UInt64((minDuration - elapsed) * 1_000_000_000))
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
