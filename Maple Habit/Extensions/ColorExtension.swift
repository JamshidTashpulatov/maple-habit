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
}

extension Color {
    
    // Calendar
    static let dashedCircleOrangeColor = Color(hex: "FFD487")
    static let selectedDateColor = Color(hex: "EC6353")

    
    // Tab Bar
    static let plusButtonColor = Color(hex: "F5F5F5")
    
    //Habit View
    static let habitTitleColor = Color(hex: "191919")
    static let pencilBgColor = Color(hex: "E6F8FF")
    static let pencilIconColor = Color(hex: "1C3557")
    
    // Calendar View
    static let weekdayTitleColor = Color(hex: "000000").opacity(0.3)
    static let calendarBgColor = Color(hex: "F8F8F8")
    static let chevronBgColor = Color(hex: "#EEEEEE")
}
