import SwiftUI

struct HabitRowView: View {
    let habit: HabitModel
    let onToggle: () -> Void
    var onEdit: (() -> Void)? = nil

    @State private var swipeOffset: CGFloat = 0

    // Правый свайп (edit), левый свайп (checkmark)
    private let actionWidth: CGFloat = 92  // 20 leading + 56 button + 16 gap
    private let snapThreshold: CGFloat = 40

    private var isSwiped: Bool { swipeOffset != 0 }
    private var isSwipedRight: Bool { swipeOffset > 0 }
    private var isSwipedLeft: Bool { swipeOffset < 0 }

    var body: some View {
        ZStack(alignment: .leading) {
            // Кнопка Edit — слева (свайп вправо)
            editButton
                .padding(.leading, 20)
                .opacity(isSwipedRight ? 1 : 0)

            // Кнопка Checkmark — справа (свайп влево)
            checkmarkButton
                .padding(.trailing, 20)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .opacity(isSwipedLeft ? 1 : 0)

            // HStack: spacer + gray card + spacer
            HStack(spacing: 0) {
                // Левый spacer при свайпе вправо
                Color.clear
                    .frame(width: max(0, swipeOffset))

                rowContent
                    .background(
                        isSwiped
                            ? RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(Color(UIColor.systemGray6))
                            : nil
                    )
                    .padding(.leading, isSwiped ? 0 : 0)
                    .padding(.trailing, isSwipedRight ? 8 : 0)
                    .padding(.leading, isSwipedLeft ? 8 : 0)

                // Правый spacer при свайпе влево
                Color.clear
                    .frame(width: max(0, -swipeOffset))
            }
            .gesture(swipeGesture)
        }
        .contentShape(Rectangle())
        .opacity(habit.isScheduledToday ? 1 : 0.4)
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: swipeOffset)
    }

    // MARK: - Row content

    private var rowContent: some View {
        HStack(spacing: 14) {
            iconView
            labelsView
            Spacer()
            toggleButton
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 20)
        .onTapGesture {
            if isSwiped {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                    swipeOffset = 0
                }
            }
        }
    }

    // MARK: - Edit button (left, swipe right)

    private var editButton: some View {
        Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                swipeOffset = 0
            }
            onEdit?()
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.pencilBgColor)
                    .frame(width: 56, height: 41)
                Image("pencil")
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Checkmark button (right, swipe left)

    private var checkmarkButton: some View {
        Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                swipeOffset = 0
            }
            onToggle()
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.green.opacity(0.15))
                    .frame(width: 56, height: 41)
                Image(systemName: "checkmark")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Color.green)
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Swipe gesture

    private var swipeGesture: some Gesture {
        DragGesture(minimumDistance: 10)
            .onChanged { value in
                let x = value.translation.width
                if x > 0 {
                    // Свайп вправо → edit
                    swipeOffset = min(x, actionWidth)
                } else {
                    // Свайп влево → checkmark
                    swipeOffset = max(x, -actionWidth)
                }
            }
            .onEnded { value in
                let x = value.translation.width
                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                    if x > snapThreshold {
                        swipeOffset = actionWidth
                    } else if x < -snapThreshold {
                        swipeOffset = -actionWidth
                    } else {
                        swipeOffset = 0
                    }
                }
            }
    }

    // MARK: - Subviews

    private var iconView: some View {
        Image(systemName: habit.iconName)
            .font(.system(size: 24, weight: .semibold))
            .foregroundStyle(isSwiped ? Color(UIColor.systemGray3) : (habit.isScheduledToday ? habit.iconColor : .gray))
    }

    private var labelsView: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(habit.title)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(isSwiped ? Color(UIColor.systemGray2) : (habit.isScheduledToday ? .primary : Color.habitTitleColor))
                .kerning(-0.23)

            Text(habit.subtitle)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(isSwiped ? Color(UIColor.systemGray3) : Color.habitTitleColor.opacity(0.3))
                .kerning(-0.23)
        }
    }

    private var toggleButton: some View {
        Button(action: onToggle) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(habit.isCompleted
                          ? Color.green.opacity(0.15)
                          : Color(UIColor.systemGray6))
                    .frame(width: 32, height: 32)

                Image(systemName: "checkmark")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(habit.isCompleted ? .green : Color(UIColor.systemGray3))
            }
        }
        .buttonStyle(.plain)
        .animation(.easeInOut(duration: 0.2), value: habit.isCompleted)
        .disabled(!habit.isScheduledToday)
        .opacity(isSwiped ? 0 : 1)
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 0) {
        HabitRowView(
            habit: HabitModel(title: "Go to bed", subtitle: "Get 8hrs of sleep",
                              iconName: "moon.fill", iconColor: .orange, isCompleted: false),
            onToggle: {}
        )
        Divider().padding(.horizontal, 20)
        HabitRowView(
            habit: HabitModel(title: "Water Plants", subtitle: "35 Mins",
                              iconName: "leaf.fill", iconColor: .green, isCompleted: true),
            onToggle: {}
        )
    }
    .background(Color.white)
}
