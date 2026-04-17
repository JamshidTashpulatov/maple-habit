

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
    static let productBackground = Color(hex: "F3F4F6")
    static let dashColor = Color(hex: "E6E6E6")
    // MARK: - Overlays
    static let overlayColor = Color.black.opacity(0.4)
    static let shadowLightColor = Color.black.opacity(0.05)
    static let shadowColor = Color.black.opacity(0.1)
    static let shadowSubtleColor = Color.black.opacity(0.04)

    // MARK: - Text
    static let secondaryTextColor = Color(hex: "3C3C43")
    static let secondaryGrayColor = Color(hex: "1919194D")
    static let habitTitleColor = Color(hex: "191919")

    // MARK: - Grays & Backgrounds
    static let dragIndicatorColor = Color(hex: "F0F0F0")
    static let grayColor = Color(hex: "B9B9B9")
    static let grayColor2 = Color(hex: "F8F8F8")
    static let grayColor3 = Color(hex: "F5F5F5")
    static let grayColor4 = Color(hex: "B8B8B8")
    static let grayxmarkColor = Color(hex: "A4A4A4")
    static let grayTitleColor = Color(hex: "B6B6B6")
    static let grayCircleColor = Color(hex: "ECECEC")
    static let grayDeviderColor = Color(hex: "0000000").opacity(0.05)
    static let grayiconColor = Color(hex: "8E8E8E")
    static let circleGrayColor = Color(hex: "#EFEFEF")
    static let statsIconBgColor = Color(hex: "F7F7F8")
    static let dividerGrayColor = Color(hex: "E0E0E0")
    static let settingsRowColor = Color(hex: "F4F4F4")
    static let colorStrokeColor = Color(hex: "F9F9F9")

    // MARK: - Buttons
    static let primaryButtonColor = Color(hex: "E8FFB8")
    static let primaryButtonTitleColor = Color(hex: "006823")
    static let primaryButtonTitleColor2 = Color(hex: "F7F7F7")
    static let accentGreenColor = Color(hex: "C3FD40")
    static let toggleGreenColor = Color(hex: "34C759")
    static let tintGreenColor = Color(hex: "8DC63F")
    static let proBadgeColor = Color(hex: "8DC63F")
    static let destructiveRedColor = Color(hex: "EF6B5A")
    static let blackButtonBGColor = Color(hex: "1C1C1C")

    // MARK: - Calendar
    static let dashedCircleOrangeColor = Color(hex: "FFD487")
    static let selectedDateColor = Color(hex: "EC6353")
    static let todayBlueColor = Color(hex: "4FB3E8")
    static let weekdayTitleColor = Color(hex: "000000").opacity(0.3)
    static let calendarBgColor = Color(hex: "F8F8F8")
    static let chevronBgColor = Color(hex: "EEEEEE")
    static let moonColor = Color(hex: "50D2FF")

    // MARK: - Habit Detail
    static let streakGreenColor = Color(hex: "5A8622")
    static let habitDoneColor = Color(hex: "B8EC4B")
    static let pencilBgColor = Color(hex: "E6F8FF")
    static let pencilIconColor = Color(hex: "1C3557")

    // MARK: - Habit Tracker
    static let startButtonBgColor = Color(hex: "E6F4D7")
    static let startButtonTextColor = Color(hex: "4D721A")
    static let cancelButtonBgColor = Color(hex: "FFEFEF")
    static let cancelButtonTextColor = Color(hex: "FF3B30")

    // MARK: - Add View
    static let seeExamplesColor = Color(hex: "006823")
    static let xmarkBgColor = Color(hex: "FEFEFF")
    static let checkmarkBgColor = Color(hex: "A3A1A5")
    static let addViewSettingsRowColor = Color(hex: "F4F4F4")
    static let defaultHabitColor = Color(hex: "4DC9F0")

    // MARK: - Color Presets
    static let presetSkyBlue = Color(hex: "50D2FF")
    static let presetBlack = Color(hex: "140F10")
    static let presetRed = Color(hex: "FF5358")
    static let presetBlue = Color(hex: "007AFF")
    static let presetGreen = Color(hex: "62BA46")
    static let presetPink = Color(hex: "F74F9E")
    static let presetPurple = Color(hex: "A550A7")
    static let presetYellow = Color(hex: "FFD700")

    // MARK: - Icon Color Palette (AddHabitView)
    static let iconCyan = Color(hex: "4DC9F0")
    static let iconBlack = Color(hex: "000000")
    static let iconCoral = Color(hex: "EC6353")
    static let iconSteelBlue = Color(hex: "4A90E2")
    static let iconLime = Color(hex: "8DC63F")
    static let iconHotPink = Color(hex: "FF69B4")
    static let iconOrange = Color(hex: "FF9500")
    static let iconViolet = Color(hex: "AF52DE")

    // MARK: - AI Chat
    static let ratingStarColor = Color(hex: "C3FD40")
    static let sendButtonColor = Color(hex: "567C06")
    
    // MARK: - Onboarding
    static let grayButtonColor = Color(hex: "787880")
    static let checkmarkButtonBGColor = Color(hex: "E1E1E1")
}
