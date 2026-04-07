//
//  AppLaunchManager.swift
//  Maple Habit
//
//  Created by Nodirbek Khudoyberdiev on 26/03/26.
//


import Foundation

struct AppLaunchManager {
    private static let key = "firstLaunchDate"
    
    static func saveLaunchIfNeeded() {
        if UserDefaults.standard.object(forKey: key) == nil {
            UserDefaults.standard.set(Date(), forKey: key)
        }
        UserDefaultsStore.registerInstallDateIfNeeded()
    }
    
    static func minutesSinceLaunch() -> Double {
        guard let date = UserDefaults.standard.object(forKey: key) as? Date else {
            return 0
        }
        return Date().timeIntervalSince(date) / 60
    }
}
