import SwiftUI

struct HabitCalendarSheetView: View {
    let habit: HabitModel
    let currentStreak: Int
    var dayStatus: ((Date) -> DayStatus)? = nil
    
    @State private var displayMonth = Date()
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                Text("\(habit.title) Streak")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.black)
                    .padding(.top, 22)
                    .padding(.bottom, 11)
                
                // Пятиугольник Streak (Badge)
                ZStack {
                    Image("habit-streak-badge")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 170, height: 170)
                    
                    VStack(spacing: 4) {
                        Text("\(currentStreak)")
                            .font(.system(size: 60, weight: .bold))
                            .foregroundColor(currentStreak > 0 ? Color(hex: "5A8622") : Color(UIColor.systemGray3))
                        
                        Text("JAN")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(currentStreak > 0 ? Color(hex: "5A8622") : Color(UIColor.systemGray3))
                    }
                    .padding(.top, 14)
                }
                .padding(.bottom, 11)
                
                HStack {
                    Text("On your")
                        .build(color: .black.opacity(0.5), font: .medium(23))
                        .kerning(-0.6)
                    Text(habit.title.lowercased())
                        .build(color: .black, font: .medium(23))
                        .kerning(-0.6)
                    Text("habit")
                        .build(color: .black.opacity(0.5), font: .medium(23))
                        .kerning(-0.6)
                    Image("moon")
                        .renderingMode(.template)
                        .foregroundStyle(Color.moonColor)
                    Text("you've")
                        .build(color: .black.opacity(0.5), font: .medium(23))
                        .kerning(-0.6)
                }
                HStack {
                    Text("built up")
                        .build(color: .black.opacity(0.5), font: .medium(23))
                        .kerning(-0.6)
                    Image("fire")
                    Text("\(currentStreak) streak")
                        .build(color: .black, font: .medium(23))
                        .kerning(-0.6)
                    Text("this month")
                        .build(color: .black.opacity(0.5), font: .medium(23))
                        .kerning(-0.6)
                }
                
                MonthlyCalendarView(
                    displayMonth: $displayMonth,
                    selectedDate: Date(),
                    onDateTap: { _ in },
                    dayStatus: dayStatus
                )
                .padding(.top, -26)
            }
        }
        .background(Color.white)
        .presentationDragIndicator(.visible)
        
    }
}

#Preview {
    HabitCalendarSheetView(habit: HabitModel(title: "Sleep", subtitle: "", iconName: "moon", iconColor: .blue), currentStreak: 1)
}
