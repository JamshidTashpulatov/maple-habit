import SwiftUI

// MARK: - Habit Template Model

struct HabitTemplate: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let iconName: String
    let iconColor: Color
    
    // Преднастройки для AddHabit
    let measurement: HabitMeasurement
    let targetValue: Int
}

let predefinedTemplates: [HabitTemplate] = [
    HabitTemplate(
        title: "Sleep",
        subtitle: "Get 8hrs of sleep",
        iconName: "icon-moon",
        iconColor: Color(hex: "50D2FF"), // Голубой
        measurement: .timer,
        targetValue: 8
    ),
    HabitTemplate(
        title: "Wish a birthday",
        subtitle: "5 Mins",
        iconName: "icon-cake",
        iconColor: Color(hex: "FF5358"), // Красный
        measurement: .timer,
        targetValue: 5
    ),
    HabitTemplate(
        title: "Water Plants",
        subtitle: "35 Mins",
        iconName: "icon-leaf",
        iconColor: Color(hex: "62BA46"), // Зеленый
        measurement: .timer,
        targetValue: 35
    ),
    HabitTemplate(
        title: "Walk",
        subtitle: "35 for a 45 Mins walk",
        iconName: "icon-shoes",
        iconColor: Color(hex: "007AFF"), // Синий
        measurement: .timer,
        targetValue: 45
    ),
    HabitTemplate(
        title: "Workout",
        subtitle: "15 Mins",
        iconName: "icon-dumbbell", // Пока системный или кастомный
        iconColor: Color(hex: "140F10"), // Черный
        measurement: .timer,
        targetValue: 15
    ),
    HabitTemplate(
        title: "Call your friend",
        subtitle: "12 Mins",
        iconName: "icon-phone",
        iconColor: Color(hex: "FF5358"), 
        measurement: .timer,
        targetValue: 12
    ),
    HabitTemplate(
        title: "Read",
        subtitle: "10 Mins",
        iconName: "icon-notebook", // Пока системный 
        iconColor: Color(hex: "A550A7"), // Фиолетовый
        measurement: .timer,
        targetValue: 10
    ),
    HabitTemplate(
        title: "Stay home",
        subtitle: "35 Mins",
        iconName: "icon-home",
        iconColor: Color(hex: "FFD700"), // Желтый
        measurement: .timer,
        targetValue: 35
    )
]

struct TemplatesView: View {
    @Binding var isPresented: Bool
    var onSelect: (HabitTemplate) -> Void

    var body: some View {
        VStack(spacing: 0) {
            // Drag indicator (псевдо)
            RoundedRectangle(cornerRadius: 3)
                .fill(Color(hex: "E0E0E0"))
                .frame(width: 40, height: 5)
                .padding(.top, 16)
                .padding(.bottom, 12)
            
            // Заголовок и крестик
            ZStack {
                Text("Habits templates")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.black)
                
                HStack {
                    Button {
                        isPresented = false
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.black)
                            .frame(width: 44, height: 44)
                            .background(Color.white)
                            .cornerRadius(22)
                            .shadow(color: .black.opacity(0.05), radius: 8, y: 2)
                    }
                    Spacer()
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
            
            // Список
            ScrollView(showsIndicators: false) {
                VStack(spacing: 32) {
                    ForEach(predefinedTemplates) { template in
                        Button {
                            onSelect(template)
                        } label: {
                            HStack(spacing: 16) {
                                // Иконка
                                let isSystem = template.iconName.contains(".")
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
                                
                                // Тексты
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
        .padding(.top, 60) // Отступ сверху для эффекта карточки
        .ignoresSafeArea(edges: .bottom)
        .frame(maxHeight: .infinity, alignment: .bottom)
        .background(Color.black.opacity(0.4).ignoresSafeArea())
    }
}

#Preview {
    TemplatesView(isPresented: .constant(true), onSelect: { _ in })
}
