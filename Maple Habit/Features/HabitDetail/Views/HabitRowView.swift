import SwiftUI
import UIKit

struct HabitRowView: View {
    let habit: HabitModel
    var partialProgress: Double = 0
    let onToggle: () -> Void
    var onSelect: (() -> Void)? = nil
    var onEdit: (() -> Void)? = nil
    var isPastDate: Bool = false
    var isFutureDate: Bool = false
    var isFailed: Bool = false

    var body: some View {
        HStack(spacing: 14) {
            iconView
            labelsView
            Spacer()
            toggleButton
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 20)
        .contentShape(Rectangle())
        .onTapGesture { onSelect?() }
        .opacity((isPastDate || isFutureDate) ? 0.6 : 1)
    }

    // MARK: - Subviews

    private var iconView: some View {
        Group {
            if UIImage(named: habit.iconName) != nil {
                Image(habit.iconName)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
            } else if UIImage(systemName: habit.iconName) != nil {
                Image(systemName: habit.iconName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
            } else {
                Image(systemName: "questionmark.circle.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
            }
        }
        .foregroundStyle(
            isFailed ? Color(UIColor.systemGray4) :
            (isPastDate || isFutureDate) ? Color(UIColor.systemGray3) :
            (habit.isScheduledToday ? habit.iconColor : .gray)
        )
    }

    private var labelsView: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 6) {
                Text(habit.title)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(
                        isFailed ? Color(UIColor.systemGray3) :
                        (isPastDate || isFutureDate) ? Color(UIColor.systemGray2) :
                        (habit.isScheduledToday ? Color.black : Color.habitTitleColor)
                    )
                    .strikethrough(isFailed)
                    .kerning(-0.23)

                if isPastDate {
                    Image("lock")

                    if habit.isCompleted {
                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(Color(UIColor.systemGray3))
                    } else if partialProgress > 0 && habit.type != .boolean {
                        ZStack {
                            Circle()
                                .stroke(style: StrokeStyle(lineWidth: 1.8, dash: [4, 2]))
                                .foregroundStyle(Color.dashedCircleOrangeColor)
                                .frame(width: 24, height: 24)
                            Image("tick_orange")
                        }
                    }
                }
            }

            Text(habit.subtitle)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(
                    isFailed ? Color(UIColor.systemGray4) :
                    (isPastDate || isFutureDate) ? Color(UIColor.systemGray3) :
                    Color.black.opacity(0.35)
                )
                .strikethrough(isFailed)
                .kerning(-0.23)
        }
    }

    @ViewBuilder
    private var toggleButton: some View {
        if isFailed {
            Color.clear.frame(width: 36, height: 36)
        } else {
            Button(action: onToggle) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(habit.isCompleted ? Color.green.opacity(0.18) : Color.grayColor2)
                        .frame(width: 36, height: 36)

                    if habit.isCompleted {
                        Image(systemName: "checkmark")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(isPastDate || isFutureDate ? Color(UIColor.black) : Color.green)
                    } else if partialProgress > 0 && habit.type != .boolean {
                        ZStack {
                            Circle()
                                .stroke(style: StrokeStyle(lineWidth: 1.8, dash: [4, 2]))
                                .foregroundStyle(Color.dashedCircleOrangeColor)
                                .frame(width: 24, height: 24)
                            Image("tick_orange")
                        }
                    }
                }
            }
            .buttonStyle(.plain)
            .animation(.easeInOut(duration: 0.2), value: habit.isCompleted)
            .disabled(!habit.isScheduledToday || isPastDate || isFutureDate || habit.isCompleted)
        }
    }
}

// MARK: - Preview

#Preview {
    HabitRowView(
        habit: HabitModel(
            title: "Read Book",
            subtitle: "30 Mins",
            iconName: "moon",
            iconColor: .blue,
            type: .timer,
            goalValue: 30
        ),
        partialProgress: 15,
        onToggle: {},
        onSelect: {},
        onEdit: {},
        isPastDate: false,
        isFutureDate: false,
        isFailed: false
    )
}
