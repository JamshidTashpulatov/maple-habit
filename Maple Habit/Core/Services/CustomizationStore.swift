import SwiftUI

// MARK: - Hero Background options

enum HeroBGStyle: String, CaseIterable, Identifiable {
    case deepBlue      = "deepBlue"
    case midnightPurple = "midnightPurple"
    case forestGreen   = "forestGreen"
    case sunsetOrange  = "sunsetOrange"
    case roseWarm      = "roseWarm"
    case charcoal      = "charcoal"

    var id: String { rawValue }

    var gradient: LinearGradient {
        switch self {
        case .deepBlue:
            return LinearGradient(colors: [Color(red: 0.05, green: 0.10, blue: 0.30), Color(red: 0.08, green: 0.18, blue: 0.45)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .midnightPurple:
            return LinearGradient(colors: [Color(red: 0.15, green: 0.05, blue: 0.30), Color(red: 0.25, green: 0.08, blue: 0.45)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .forestGreen:
            return LinearGradient(colors: [Color(red: 0.04, green: 0.22, blue: 0.14), Color(red: 0.06, green: 0.32, blue: 0.22)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .sunsetOrange:
            return LinearGradient(colors: [Color(red: 0.30, green: 0.10, blue: 0.05), Color(red: 0.45, green: 0.20, blue: 0.06)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .roseWarm:
            return LinearGradient(colors: [Color(red: 0.28, green: 0.06, blue: 0.14), Color(red: 0.40, green: 0.10, blue: 0.22)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .charcoal:
            return LinearGradient(colors: [Color(red: 0.08, green: 0.08, blue: 0.10), Color(red: 0.14, green: 0.14, blue: 0.17)], startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }

    var previewColors: [Color] {
        switch self {
        case .deepBlue:      return [Color(red: 0.05, green: 0.10, blue: 0.30), Color(red: 0.08, green: 0.18, blue: 0.45)]
        case .midnightPurple: return [Color(red: 0.15, green: 0.05, blue: 0.30), Color(red: 0.25, green: 0.08, blue: 0.45)]
        case .forestGreen:   return [Color(red: 0.04, green: 0.22, blue: 0.14), Color(red: 0.06, green: 0.32, blue: 0.22)]
        case .sunsetOrange:  return [Color(red: 0.30, green: 0.10, blue: 0.05), Color(red: 0.45, green: 0.20, blue: 0.06)]
        case .roseWarm:      return [Color(red: 0.28, green: 0.06, blue: 0.14), Color(red: 0.40, green: 0.10, blue: 0.22)]
        case .charcoal:      return [Color(red: 0.08, green: 0.08, blue: 0.10), Color(red: 0.14, green: 0.14, blue: 0.17)]
        }
    }

    var label: String {
        switch self {
        case .deepBlue:       return "Deep Blue"
        case .midnightPurple: return "Midnight"
        case .forestGreen:    return "Forest"
        case .sunsetOrange:   return "Sunset"
        case .roseWarm:       return "Rose"
        case .charcoal:       return "Charcoal"
        }
    }
}

// MARK: - Primary Accent Color options

enum PrimaryAccentColor: String, CaseIterable, Identifiable {
    case green  = "green"
    case blue   = "blue"
    case purple = "purple"
    case orange = "orange"
    case pink   = "pink"
    case teal   = "teal"

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .green:  return Color(red: 0.20, green: 0.78, blue: 0.35)
        case .blue:   return Color(red: 0.20, green: 0.50, blue: 0.95)
        case .purple: return Color(red: 0.55, green: 0.25, blue: 0.95)
        case .orange: return Color(red: 0.95, green: 0.50, blue: 0.10)
        case .pink:   return Color(red: 0.95, green: 0.25, blue: 0.55)
        case .teal:   return Color(red: 0.10, green: 0.75, blue: 0.75)
        }
    }

    var label: String { rawValue.capitalized }
}

// MARK: - App Icon options

struct AppIconOption: Identifiable {
    let id: String
    let displayName: String
    let previewImageName: String
}

// MARK: - Store

final class CustomizationStore: ObservableObject {
    static let shared = CustomizationStore()

    @AppStorage("heroBGStyle") var heroBGStyleRaw: String = HeroBGStyle.deepBlue.rawValue
    @AppStorage("primaryAccentColor") var primaryAccentColorRaw: String = PrimaryAccentColor.green.rawValue

    var heroBGStyle: HeroBGStyle {
        get { HeroBGStyle(rawValue: heroBGStyleRaw) ?? .deepBlue }
        set { heroBGStyleRaw = newValue.rawValue }
    }

    var primaryAccentColor: PrimaryAccentColor {
        get { PrimaryAccentColor(rawValue: primaryAccentColorRaw) ?? .green }
        set { primaryAccentColorRaw = newValue.rawValue }
    }

    private init() {}
}
