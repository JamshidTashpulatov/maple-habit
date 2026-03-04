//
//  ColorExtension.swift
//  Maple Habit
//
//  Created by Marsel Khasanov on 27/02/26.
//

import SwiftUI

extension Color {
    init(hex: String) {
        let scanner = Scanner(string: hex)
        _ = scanner.scanString("#")

        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)

        let red   = Double((rgb >> 16) & 0xFF) / 255.0
        let green = Double((rgb >> 8)  & 0xFF) / 255.0
        let blue  = Double( rgb        & 0xFF) / 255.0

        self.init(red: red, green: green, blue: blue)
    }
    
    // Converts Color back to a hex string
    func toHex() -> String? {
        let uic = UIColor(self)
        guard let components = uic.cgColor.components, components.count >= 3 else {
            return nil
        }
        let r = Float(components[0])
        let g = Float(components[1])
        let b = Float(components[2])
        var a = Float(1.0)
        
        if components.count >= 4 {
            a = Float(components[3])
        }
        
        if a != Float(1.0) {
            return String(format: "%02lX%02lX%02lX%02lX", lroundf(r * 255), lroundf(g * 255), lroundf(b * 255), lroundf(a * 255))
        } else {
            return String(format: "%02lX%02lX%02lX", lroundf(r * 255), lroundf(g * 255), lroundf(b * 255))
        }
    }
}

extension Color {
    
    // Font Color
    static let secondaryTextColor = Color(hex:"3C3C4399")
    static let secondaryGrayColor = Color(hex: "1919194D")
    
    // Common
    static let dragIndicatorColor = Color(hex: "F0F0F0")
    static let grayColor = Color(hex: "B9B9B9")
    static let grayColor2 = Color(hex: "F8F8F8")
    static let grayxmarkColor = Color(hex: "A4A4A4")
    static let grayTitleColor = Color(hex: "B6B6B6")
    static let grayCircleColor = Color(hex: "ECECEC")
    static let grayDeviderColor = Color(hex: "0000000").opacity(0.05)
    static let grayiconColor = Color(hex: "8E8E8E")
    static let moonColor = Color(hex: "50D2FF")
    static let circleGrayColor = Color(hex: "#EFEFEF")

    
    // Buttons
    static let primaryButtonColor = Color(hex: "E8FFB8")
    static let primaryButtonTitleColor = Color(hex: "006823")
    static let primaryButtonTitleColor2 = Color(hex: "F7F7F7")
    
    
    // Calendar
    static let dashedCircleOrangeColor = Color(hex: "FFD487")
    static let selectedDateColor = Color(hex: "EC6353")

    
    // Tab Bar
    static let grayButtonColor = Color(hex: "F5F5F5")
    
    //Habit View
    static let habitTitleColor = Color(hex: "191919")
    static let pencilBgColor = Color(hex: "E6F8FF")
    static let pencilIconColor = Color(hex: "1C3557")
    
    // Calendar View
    static let weekdayTitleColor = Color(hex: "000000").opacity(0.3)
    static let calendarBgColor = Color(hex: "F8F8F8")
    static let chevronBgColor = Color(hex: "EEEEEE")
    
    // Add View
    static let seeExamplesColor = Color(hex: "006823")
    static let xmarkBgColor = Color(hex: "FEFEFF")
    static let checkmarkBgColor = Color(hex: "A3A1A5")
    static let addViewSettingsRowColor = Color(hex: "F4F4F4")
}
