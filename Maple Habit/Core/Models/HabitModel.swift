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
    
    // Tracking Type
    var type: HabitType = .boolean
    var goalValue: Double = 0 // e.g., 30 for 30 min, 10000 for steps
    
    // Streak scheduling
    var streakType: StreakType = .daily
    var streakWeekDays: Set<Int> = [0,1,2,3,4,5,6]   // 0 = Monday
    var streakMonthDays: Set<Int> = []
    var streakInterval: Int = 2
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
        streakInterval: Int = 2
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
    }
    
    // MARK: - Codable Conformance
    
    enum CodingKeys: String, CodingKey {
        case id, title, subtitle, iconName, iconColorHex, isCompleted, isScheduledToday, createdAt
        case type, goalValue
        case streakType, streakWeekDays, streakMonthDays, streakInterval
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
    }
}
