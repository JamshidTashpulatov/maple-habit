import SwiftUI
import UIKit

// MARK: - Habit Template Model

struct HabitTemplate: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let iconName: String
    let iconColor: Color

    let measurement: HabitMeasurement
    let targetValue: Int
}

let predefinedTemplates: [HabitTemplate] = [
    HabitTemplate(
        title: "Drink Water",
        subtitle: "2,000 ml",
        iconName: "drop.fill",
        iconColor: Color.iconSteelBlue,
        measurement: .volume,
        targetValue: 2000
    ),
    HabitTemplate(
        title: "Walk",
        subtitle: "45 mins",
        iconName: "figure.walk.circle.fill",
        iconColor: Color.tintGreenColor,
        measurement: .timer,
        targetValue: 45
    ),
    HabitTemplate(
        title: "Exercise",
        subtitle: "30 mins",
        iconName: "figure.strengthtraining.traditional.circle.fill",
        iconColor: Color.selectedDateColor,
        measurement: .timer,
        targetValue: 30
    ),
    HabitTemplate(
        title: "Sleep Early",
        subtitle: "Before 11 PM",
        iconName: "moon.stars.fill",
        iconColor: Color.presetSkyBlue,
        measurement: .count,
        targetValue: 1
    ),
    HabitTemplate(
        title: "Wake Up Early",
        subtitle: "Before 7 AM",
        iconName: "sunrise.fill",
        iconColor: Color.iconOrange,
        measurement: .count,
        targetValue: 1
    ),
    HabitTemplate(
        title: "Meditate",
        subtitle: "10 mins",
        iconName: "brain.head.profile",
        iconColor: Color.iconViolet,
        measurement: .timer,
        targetValue: 10
    ),
    HabitTemplate(
        title: "Journal",
        subtitle: "5 mins",
        iconName: "pencil.and.outline",
        iconColor: Color.presetPurple,
        measurement: .timer,
        targetValue: 5
    ),
    HabitTemplate(
        title: "No Social Media",
        subtitle: "0 minutes",
        iconName: "iphone.slash.circle.fill",
        iconColor: Color.grayColor4,
        measurement: .timer,
        targetValue: 0
    ),
    HabitTemplate(
        title: "Read",
        subtitle: "20 mins",
        iconName: "book.fill",
        iconColor: Color.iconSteelBlue,
        measurement: .timer,
        targetValue: 20
    ),
    HabitTemplate(
        title: "Learn English",
        subtitle: "15 mins",
        iconName: "globe.americas.fill",
        iconColor: Color.iconCyan,
        measurement: .timer,
        targetValue: 15
    ),
    HabitTemplate(
        title: "Practice Skill",
        subtitle: "30 mins",
        iconName: "hammer.fill",
        iconColor: Color.iconOrange,
        measurement: .timer,
        targetValue: 30
    ),
    HabitTemplate(
        title: "Listen to Podcast",
        subtitle: "20 mins",
        iconName: "headphones.circle.fill",
        iconColor: Color.iconHotPink,
        measurement: .timer,
        targetValue: 20
    ),
    HabitTemplate(
        title: "Plan Your Day",
        subtitle: "5 mins",
        iconName: "checklist",
        iconColor: Color.tintGreenColor,
        measurement: .timer,
        targetValue: 5
    ),
    HabitTemplate(
        title: "Deep Work",
        subtitle: "60 mins",
        iconName: "timer.circle.fill",
        iconColor: Color.presetBlack,
        measurement: .timer,
        targetValue: 60
    ),
    HabitTemplate(
        title: "Review Your Day",
        subtitle: "5 mins",
        iconName: "note.text",
        iconColor: Color.presetPurple,
        measurement: .timer,
        targetValue: 5
    ),
    HabitTemplate(
        title: "No Phone Before Sleep",
        subtitle: "30 mins",
        iconName: "bed.double.fill",
        iconColor: Color.presetSkyBlue,
        measurement: .timer,
        targetValue: 30
    ),
    HabitTemplate(
        title: "Clean Your Space",
        subtitle: "10 mins",
        iconName: "sparkles",
        iconColor: Color.tintGreenColor,
        measurement: .timer,
        targetValue: 10
    ),
    HabitTemplate(
        title: "No Sugar",
        subtitle: "0 servings",
        iconName: "nosign",
        iconColor: Color.grayColor4,
        measurement: .count,
        targetValue: 0
    )
]

struct TemplatesView: View {
    @Binding var isPresented: Bool
    var onSelect: (HabitTemplate) -> Void

    var body: some View {
        VStack(spacing: 0) {
            DragIndicator()
                .padding(.top, 16)
                .padding(.bottom, 12)

            ZStack {
                Text("Habits templates")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.black)

                HStack {
                    CloseButton {
                        isPresented = false
                    }
                    Spacer()
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 32) {
                    ForEach(predefinedTemplates) { template in
                        Button {
                            onSelect(template)
                        } label: {
                            HStack(spacing: 16) {

                                let isSystem = UIImage(systemName: template.iconName) != nil
                                Group {
                                    if isSystem {
                                        Image(systemName: template.iconName)
                                            .font(.system(size: 24))
                                    } else {
                                        Image(template.iconName)
                                            .renderingMode(.template)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 24, height: 24)
                                    }
                                }
                                .foregroundColor(Color(UIColor.systemGray2))
                                .frame(width: 24, height: 24)

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(template.title)
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundColor(.black)

                                    Text(template.subtitle)
                                        .font(.system(size: 14, weight: .regular))
                                        .foregroundColor(Color(UIColor.systemGray))
                                }

                                Spacer()
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
        .padding(.top, 60) 
        .ignoresSafeArea(edges: .bottom)
        .frame(maxHeight: .infinity, alignment: .bottom)
        .background(
            Color.overlayColor
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation { isPresented = false }
                }
        )
    }
}

#Preview {
    TemplatesView(isPresented: .constant(true), onSelect: { _ in })
}
