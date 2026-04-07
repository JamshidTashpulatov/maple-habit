//
//  UserDefaultStore.swift
//  Maple Habit
//
//  Created by Nodirbek Khudoyberdiev on 23/03/26.
//

import Foundation

@propertyWrapper
struct UserDefaultsValue<T> {
    let key: String
    let defaultValue: T
    var wrappedValue: T {
        get {
            UserDefaults.standard.object(forKey: key) as? T ?? defaultValue
        }
        set {
            UserDefaults.standard.set(newValue, forKey: key)
        }
    }
}


struct UserDefaultsStore {
    enum Keys: String {
        case isSubscribed
        case usedCount
        case pushSent
        case appInstallDate
    }
    
    @UserDefaultsValue(key: Keys.isSubscribed.rawValue, defaultValue: false)
    static var isSubscribed: Bool
    
    @UserDefaultsValue(key: Keys.pushSent.rawValue, defaultValue: false)
    static var pushSent: Bool
    
    @UserDefaultsValue(key: Keys.usedCount.rawValue, defaultValue: 0)
    static var usedCount: Int
    
    static var appInstallDate: Date {
        get {
            if let d = UserDefaults.standard.object(forKey: Keys.appInstallDate.rawValue) as? Date {
                return d
            }
            let now = Date()
            UserDefaults.standard.set(now, forKey: Keys.appInstallDate.rawValue)
            return now
        }
    }
    
    static func registerInstallDateIfNeeded() {
        if UserDefaults.standard.object(forKey: Keys.appInstallDate.rawValue) == nil {
            UserDefaults.standard.set(Date(), forKey: Keys.appInstallDate.rawValue)
        }
    }
}
