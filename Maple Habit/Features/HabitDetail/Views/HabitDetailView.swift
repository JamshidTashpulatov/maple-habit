import SwiftUI

struct HabitDetailView: View {
    let habit: HabitModel
    @Binding var isPresented: Bool
    var onEdit: (() -> Void)? = nil
    var onFail: (() -> Void)? = nil
    var dayStatus: ((Date) -> DayStatus)? = nil
    var isHabitCompleted: ((Date) -> Bool)? = nil
    var onToggle: (() -> Void)? = nil
    var onTrack: (() -> Void)? = nil
    var onDelete: (() -> Void)? = nil

    @State private var showCalendarSheet = false
    @State private var isShowingDeleteConfirm = false

    let currentStreak: Int
    let bestStreak: Int
    let totalLogs: Int

    private var last7Days: [Date] {
        let today = Calendar.current.startOfDay(for: Date())
        return (0..<7).reversed().compactMap { offset in
            Calendar.current.date(byAdding: .day, value: -offset, to: today)
        }
    }

    var body: some View {
        VStack(spacing: 0) {

            HStack {
                Text(habit.title)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.black)

                Spacer()

                Button {
                    onEdit?()
                } label: {
                    ZStack {
                        Circle()
                            .fill(Color.grayColor3)
                            .frame(width: 35, height: 35)
                        Image("pencil")
                            .resizable()
                            .renderingMode(.template)
                            .foregroundColor(Color.grayiconColor)
                            .frame(width: 16, height: 16)
                    }
                }
            }
            .padding(.top, 24)
            .padding(.horizontal, 24)
            .padding(.bottom, 16)

            StreakBadge(streakCount: currentStreak)
            .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)
            .zIndex(1)

            VStack(spacing: 0) {
                Text("Habit Streak")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.black)
                    .padding(.top, 70)
                    .padding(.bottom, 22)

                HStack(spacing: 12) {
                    ForEach(last7Days, id: \.self) { date in
                        let dayNum = Calendar.current.component(.day, from: date)
                        let isDone = isHabitCompleted?(date) ?? false
                        let isFuture = date > Calendar.current.startOfDay(for: Date())
                        let isBeforeCreation = date < Calendar.current.startOfDay(for: habit.createdAt)
                        let isMissed = !isDone && !isFuture && !isBeforeCreation

                        VStack(spacing: 8) {
                            ZStack {
                                Circle()
                                    .fill(isDone ? Color.habitDoneColor : Color.grayCircleColor)
                                    .frame(width: 32, height: 32)

                                if isDone {
                                    Image("todayCircle")
                                        .resizable()
                                        .frame(width: 32, height: 32)
                                } else if isMissed {
                                    Image("xmark")
                                        .resizable()
                                        .renderingMode(.template)
                                        .frame(width: 11, height: 11)
                                        .foregroundStyle(Color.grayxmarkColor)
                                }
                            }

                            Text("\(dayNum)")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(Color.grayColor)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 12)

                Line()
                    .stroke(style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                    .frame(height: 1)
                    .foregroundColor(Color.grayDeviderColor)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 16)

                Button {
                    showCalendarSheet = true
                } label: {
                    Text("See all streaks")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color.grayTitleColor)
                }
                .padding(.bottom, 20)
            }
            .background(Color.grayColor2)
            .cornerRadius(24)
            .padding(.horizontal, 24)
            .padding(.top, -65)
            .padding(.bottom, 32)

            HStack {
                Spacer()
                StatItemView(value: bestStreak, title: "Best", iconLeft: "detail-laurel-left", iconRight: "detail-laurel-right")
                Spacer()
                StatItemView(value: currentStreak, title: "Ongoing", iconLeft: nil, iconRight: "detail-fire")
                Spacer()
                StatItemView(value: totalLogs, title: "Total", iconLeft: nil, iconRight: "detail-moon")
                Spacer()
            }
            .padding(.bottom, 24)

            HStack(spacing: 16) {
                Button {
                    isPresented = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        if habit.type != .boolean && !habit.isCompleted {
                            onTrack?()
                        } else {
                            onToggle?()
                        }
                    }
                } label: {
                    Text(habit.isCompleted ? "Un-complete" : "Complete")
                        .font(.system(size: 18, weight: .bold))
                        .kerning(-0.23)
                        .foregroundColor(Color.primaryButtonTitleColor)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.primaryButtonColor)
                        .cornerRadius(28)
                }

                Button {
                    onFail?()
                    isPresented = false
                } label: {
                    Text("Fail")
                        .font(.system(size: 18, weight: .bold))
                        .kerning(-0.23)
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.primaryButtonTitleColor2)
                        .cornerRadius(28)
                }
                
                Button {
                    isShowingDeleteConfirm = true
                } label: {
                    ZStack {
                        Circle()
                            .fill(Color.grayColor2)
                            .frame(width: 56, height: 56)
                        Image(systemName: "trash.fill")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(Color(hex: "FE764D"))
                    }
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .alert("Delete habit?", isPresented: $isShowingDeleteConfirm) {
            Button("Delete", role: .destructive) {
                onDelete?()
                isPresented = false
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will permanently remove this habit and its history.")
        }
        .sheet(isPresented: $showCalendarSheet) {
            HabitCalendarSheetView(
                habit: habit,
                currentStreak: currentStreak,
                dayStatus: { date in
                    let isDone = isHabitCompleted?(date) ?? false
                    if isDone { return .completed }
                    let today = Calendar.current.startOfDay(for: Date())
                    let target = Calendar.current.startOfDay(for: date)
                    let created = Calendar.current.startOfDay(for: habit.createdAt)

                    if target > today { return .none }
                    if target < created { return .none }
                    return .missed
                }
            )
        }
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        let sampleHabit = HabitModel(title: "Sleep", subtitle: "", iconName: "moon", iconColor: .blue)
        HabitDetailView(
            habit: sampleHabit,
            isPresented: .constant(true),
            currentStreak: 5,
            bestStreak: 12,
            totalLogs: 30
        )
    }
}
