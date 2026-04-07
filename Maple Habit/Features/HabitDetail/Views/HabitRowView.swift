import SwiftUI

struct HabitRowView: View {
    let habit: HabitModel
    var partialProgress: Double = 0
    let onToggle: () -> Void
    var onSelect: (() -> Void)? = nil
    var onEdit: (() -> Void)? = nil
    var isPastDate: Bool = false
    var isFutureDate: Bool = false
    var isFailed: Bool = false

    @State private var swipeOffset: CGFloat = 0

    private let actionWidth: CGFloat = 92  
    private let snapThreshold: CGFloat = 40

    private var isSwiped: Bool { swipeOffset != 0 }
    private var isSwipedRight: Bool { swipeOffset > 0 }
    private var isSwipedLeft: Bool { swipeOffset < 0 }

    var body: some View {
        ZStack(alignment: .leading) {

            editButton
                .padding(.leading, 20)
                .opacity(isSwipedRight ? 1 : 0)

            checkmarkButton
                .padding(.trailing, 20)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .opacity(isSwipedLeft ? 1 : 0)

            HStack(spacing: 0) {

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

                Color.clear
                    .frame(width: max(0, -swipeOffset))
            }
            .gesture(swipeGesture)
        }
        .contentShape(Rectangle())
        .opacity((isPastDate || isFutureDate) ? 0.6 : 1)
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
            } else {
                onSelect?()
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
            guard !habit.isCompleted else { return }
            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                swipeOffset = 0
            }
            onToggle()
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(habit.isCompleted ? Color.green.opacity(0.3) : Color.green.opacity(0.15))
                    .frame(width: 56, height: 41)
                Image(systemName: habit.isCompleted ? "checkmark.seal.fill" : "checkmark")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Color.green)
            }
        }
        .buttonStyle(.plain)
        .disabled(habit.isCompleted)
    }

    // MARK: - Swipe gesture

    private var swipeGesture: some Gesture {
        DragGesture(minimumDistance: 10)
            .onChanged { value in
                let x = value.translation.width
                if x > 0 {

                    swipeOffset = min(x, actionWidth)
                } else if !isPastDate && !isFutureDate {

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
        Image(habit.iconName)
            .renderingMode(.template)
            .resizable()
            .scaledToFit()
            .frame(width: 24, height: 24)
            .foregroundStyle(isSwiped ? Color(UIColor.systemGray3) : (isFailed ? Color(UIColor.systemGray4) : ((isPastDate || isFutureDate) ? Color(UIColor.systemGray3) : (habit.isScheduledToday ? habit.iconColor : .gray))))
    }

    private var labelsView: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 6) {
                Text(habit.title)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(isFailed ? Color(UIColor.systemGray3) : (isSwiped || isPastDate || isFutureDate ? Color(UIColor.systemGray2) : (habit.isScheduledToday ? .primary : Color.habitTitleColor)))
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
                            .stroke(
                                style: StrokeStyle(
                                    lineWidth: 1.8,
                                    dash: [4, 2]
                                )
                            )
                            .foregroundStyle(Color.dashedCircleOrangeColor)
                            .frame(width: 24, height: 24)

                        Image("tick_orange")
                    }
                    }
                }
            }

            Text(habit.subtitle)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(isFailed ? Color(UIColor.systemGray4) : (isSwiped || isPastDate || isFutureDate ? Color(UIColor.systemGray3) : Color.habitTitleColor.opacity(0.3)))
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

                        Circle()
                            .stroke(
                                style: StrokeStyle(
                                    lineWidth: 1.8,
                                    dash: [4, 2]
                                )
                            )
                            .foregroundStyle(Color.dashedCircleOrangeColor)
                            .frame(width: 24, height: 24)

                        Image("tick_orange")
                    }
                }
            }
            .buttonStyle(.plain)
            .animation(.easeInOut(duration: 0.2), value: habit.isCompleted)
            .disabled(!habit.isScheduledToday || isPastDate || isFutureDate || habit.isCompleted)
            .opacity(isSwiped ? 0 : 1)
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
