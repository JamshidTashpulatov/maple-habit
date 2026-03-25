//
//  AppConfig.swift
//  Maple Habit
//
//  Created by Nodirbek Khudoyberdiev on 25/03/26.
//


import Foundation

struct AppConfig: Decodable {
    let apiKey: String
    let closeDelay: Int
    let freeLimit: Int
    let termsOfUse: String
    let privacyPolicy: String
    let shareURL: String
    let contactMail: String
    let offerProductID: String
}
