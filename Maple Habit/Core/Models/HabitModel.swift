import SwiftUI

enum HabitType: String, CaseIterable, Codable {
    case boolean = "Complete"
    case timer = "Timer"
    case count = "Count"
    case volume = "Volume"
    case distance = "Distance"
    case steps = "Steps"
    case reps = "Reps"

    var unit: String {
        switch self {
        case .boolean: return ""
        case .timer: return "min"
        case .count: return "times"
        case .volume: return "ml"
        case .distance: return "km"
        case .steps: return "steps"
        case .reps: return "reps"
        }
    }
}

struct HabitModel: Identifiable, Codable {
    let id: UUID
    var title: String
    var subtitle: String
    var iconName: String
    var iconColor: Color
    var isCompleted: Bool
    var isScheduledToday: Bool
    var createdAt: Date = Date()

    var type: HabitType = .boolean
    var goalValue: Double = 0 

    var streakType: StreakType = .daily
    var streakWeekDays: Set<Int> = [0,1,2,3,4,5,6]   
    var streakMonthDays: Set<Int> = []
    var streakInterval: Int = 2
    
    var hasReminder: Bool = false
    var reminderTimeRaw: String? = nil
    init(
        id: UUID = UUID(),
        title: String,
        subtitle: String,
        iconName: String,
        iconColor: Color,
        isCompleted: Bool = false,
        isScheduledToday: Bool = true,
        createdAt: Date = Date(),
        type: HabitType = .boolean,
        goalValue: Double = 0,
        streakType: StreakType = .daily,
        streakWeekDays: Set<Int> = [0,1,2,3,4,5,6],
        streakMonthDays: Set<Int> = [],
        streakInterval: Int = 2,
        hasReminder: Bool = false,
        reminderTimeRaw: String? = nil
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.iconName = iconName
        self.iconColor = iconColor
        self.isCompleted = isCompleted
        self.isScheduledToday = isScheduledToday
        self.createdAt = createdAt

        self.type = type
        self.goalValue = goalValue

        self.streakType = streakType
        self.streakWeekDays = streakWeekDays
        self.streakMonthDays = streakMonthDays
        self.streakInterval = streakInterval
        self.hasReminder = hasReminder
        self.reminderTimeRaw = reminderTimeRaw
    }

    // MARK: - Codable Conformance

    enum CodingKeys: String, CodingKey {
        case id, title, subtitle, iconName, iconColorHex, isCompleted, isScheduledToday, createdAt
        case type, goalValue
        case streakType, streakWeekDays, streakMonthDays, streakInterval
        case hasReminder, reminderTimeRaw
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(UUID.self, forKey: .id)
        self.title = try container.decode(String.self, forKey: .title)
        self.subtitle = try container.decode(String.self, forKey: .subtitle)
        self.iconName = try container.decode(String.self, forKey: .iconName)
        let hex = try container.decode(String.self, forKey: .iconColorHex)
        self.iconColor = Color(hex: hex)
        self.isCompleted = try container.decode(Bool.self, forKey: .isCompleted)
        self.isScheduledToday = try container.decode(Bool.self, forKey: .isScheduledToday)
        self.createdAt = try container.decode(Date.self, forKey: .createdAt)

        self.type = try container.decodeIfPresent(HabitType.self, forKey: .type) ?? .boolean
        self.goalValue = try container.decodeIfPresent(Double.self, forKey: .goalValue) ?? 0

        self.streakType = try container.decode(StreakType.self, forKey: .streakType)
        self.streakWeekDays = try container.decode(Set<Int>.self, forKey: .streakWeekDays)
        self.streakMonthDays = try container.decode(Set<Int>.self, forKey: .streakMonthDays)
        self.streakInterval = try container.decode(Int.self, forKey: .streakInterval)
        self.hasReminder = try container.decodeIfPresent(Bool.self, forKey: .hasReminder) ?? false
        self.reminderTimeRaw = try container.decodeIfPresent(String.self, forKey: .reminderTimeRaw)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(title, forKey: .title)
        try container.encode(subtitle, forKey: .subtitle)
        try container.encode(iconName, forKey: .iconName)
        try container.encode(iconColor.toHex() ?? "000000", forKey: .iconColorHex)
        try container.encode(isCompleted, forKey: .isCompleted)
        try container.encode(isScheduledToday, forKey: .isScheduledToday)
        try container.encode(createdAt, forKey: .createdAt)

        try container.encode(type, forKey: .type)
        try container.encode(goalValue, forKey: .goalValue)

        try container.encode(streakType, forKey: .streakType)
        try container.encode(streakWeekDays, forKey: .streakWeekDays)
        try container.encode(streakMonthDays, forKey: .streakMonthDays)
        try container.encode(streakInterval, forKey: .streakInterval)
        try container.encode(hasReminder, forKey: .hasReminder)
        if let rt = reminderTimeRaw {
            try container.encode(rt, forKey: .reminderTimeRaw)
        }
    }
}
