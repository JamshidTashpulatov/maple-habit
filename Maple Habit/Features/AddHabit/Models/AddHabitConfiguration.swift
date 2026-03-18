import SwiftUI

// MARK: - Reminder Settings Enum
enum ReminderTime: String, CaseIterable, Identifiable {
    case min30 = "30 Mins"
    case min10 = "10 Mins"
    case min5 = "5 Mins"
    case hour1 = "1 Hour"
    case day1 = "1 Day"
    case min20 = "20 Mins"

    var id: String { self.rawValue }

    var timeInterval: TimeInterval {
        switch self {
        case .min5: return 5 * 60
        case .min10: return 10 * 60
        case .min20: return 20 * 60
        case .min30: return 30 * 60
        case .hour1: return 60 * 60
        case .day1: return 24 * 60 * 60
        }
    }
}

// MARK: - Habit Measurement Enum
enum HabitMeasurement: String, CaseIterable, Identifiable {
    case timer = "Timer"
    case count = "Count"
    case volume = "Volume"
    case distance = "Distance"
    case steps = "Steps"
    case repsSets = "Reps / Sets"

    var id: String { self.rawValue }

    var image: Image {
        switch self {
        case .timer: return Image("timer") 
        case .count: return Image("count")
        case .volume: return Image("volume")
        case .distance: return Image("distance")
        case .steps: return Image("steps")
        case .repsSets: return Image("reps")
        }
    }

    var toHabitType: HabitType {
        switch self {
        case .timer: return .timer
        case .count: return .count
        case .volume: return .volume
        case .distance: return .distance
        case .steps: return .steps
        case .repsSets: return .reps
        }
    }
}

// MARK: - Habit Category Enum
enum HabitCategory: String, CaseIterable, Identifiable {
    case health = "Health"
    case mindfulness = "Mindfulness"
    case fitness = "Fitness"
    case learning = "Learning"
    case productivity = "Productivity"
    case selfCare = "Self-care"
    case home = "Home"
    case family = "Family & Relationships"
    case finance = "Finance"

    var id: String { self.rawValue }

    var iconName: String {
        switch self {
        case .health: return "category_health"
        case .mindfulness: return "category_mindfulness"
        case .fitness: return "category_fitness"
        case .learning: return "category_learning"
        case .productivity: return "category_productivity"
        case .selfCare: return "category_selfcare"
        case .home: return "category_home"
        case .family: return "category_family"
        case .finance: return "category_finance"
        }
    }
}

enum StreakType: String, CaseIterable, Codable {
    case daily = "Daily"
    case monthly = "Monthly"
    case intervals = "Intervals"
}
