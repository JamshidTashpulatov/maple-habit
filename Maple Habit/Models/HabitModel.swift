import SwiftUI

struct HabitModel: Identifiable {
    let id: UUID
    var title: String
    var subtitle: String
    var iconName: String
    var iconColor: Color
    var isCompleted: Bool
    var isScheduledToday: Bool

    init(
        id: UUID = UUID(),
        title: String,
        subtitle: String,
        iconName: String,
        iconColor: Color,
        isCompleted: Bool = false,
        isScheduledToday: Bool = true
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.iconName = iconName
        self.iconColor = iconColor
        self.isCompleted = isCompleted
        self.isScheduledToday = isScheduledToday
    }
}
