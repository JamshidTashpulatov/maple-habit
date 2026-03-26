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
    }
    
    @UserDefaultsValue(key: Keys.isSubscribed.rawValue, defaultValue: false)
    static var isSubscribed: Bool
    
    @UserDefaultsValue(key: Keys.pushSent.rawValue, defaultValue: false)
    static var pushSent: Bool
    
    @UserDefaultsValue(key: Keys.usedCount.rawValue, defaultValue: 0)
    static var usedCount: Int
}
