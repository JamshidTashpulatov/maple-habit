import SwiftUI

struct CalendarDayView: View {
    let date: Date
    let isSelected: Bool
    let completionIndicator: CompletionIndicator

    enum CompletionIndicator {
        case completed
        case skipped
        case today
        case missed
        case empty
        case disabled
    }

    // MARK: - Computed

    private var weekdayText: String {
        date.formatted(.dateTime.weekday(.abbreviated))
    }

    private var dayNumberText: String {
        date.formatted(.dateTime.day())
    }

    // MARK: - Body

    private var isDisabled: Bool { completionIndicator == .disabled }

    var body: some View {
        VStack(spacing: 12) {
            Text(weekdayText)
                .font(.system(size: 14.4, weight: .bold))
                .foregroundStyle(isDisabled ? Color.white.opacity(0.18) : (isSelected ? Color.selectedDateColor : Color.white.opacity(0.5)))

            Text(dayNumberText)
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(isDisabled ? Color.white.opacity(0.2) : (isSelected ? Color.white : Color.white.opacity(0.6)))

            indicatorView
        }
        .frame(width: 60, height: 121)
        .background(
            isSelected && !isDisabled
                ? Color.white.opacity(0.08)
                : Color.clear
        )
        .clipShape(RoundedRectangle(cornerRadius: 100, style: .continuous))
    }

    // MARK: - Indicator

    @ViewBuilder
    private var indicatorView: some View {
        switch completionIndicator {
        case .completed:
            Circle()
                .fill(Color.green)
                .frame(width: 24, height: 24)
                .overlay {
                    Image("leaf")
                        .resizable()
                        .renderingMode(.template)
                        .foregroundStyle(.white)
                        .frame(width: 12, height: 12)
                }

        case .skipped:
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

        case .today:
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.8), style: StrokeStyle(lineWidth: 1.8, dash: [4, 2]))
                    .frame(width: 24, height: 24)
            }
        case .missed:
            ZStack {
                Circle()
                    .fill(Color(UIColor.systemGray5))
                    .frame(width: 24, height: 24)
                Image(systemName: "xmark")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(Color(UIColor.systemGray2))
            }
        case .empty:
            Circle()
                .strokeBorder(Color.white.opacity(0.22), lineWidth: 1.8)
                .frame(width: 24, height: 24)
        case .disabled:
            Circle()
                .fill(Color.white.opacity(0.06))
                .frame(width: 24, height: 24)
                .overlay(
                    Image(systemName: "minus")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(Color.white.opacity(0.2))
                )
        }
    }
}

// MARK: - Preview

#Preview {
    HStack(spacing: 0) {
        CalendarDayView(date: Calendar.current.date(byAdding: .day, value: -3, to: Date())!, isSelected: false, completionIndicator: .completed)
        CalendarDayView(date: Calendar.current.date(byAdding: .day, value: -2, to: Date())!, isSelected: false, completionIndicator: .completed)
        CalendarDayView(date: Calendar.current.date(byAdding: .day, value: -1, to: Date())!, isSelected: false, completionIndicator: .skipped)
        CalendarDayView(date: Date(), isSelected: true, completionIndicator: .today)
        CalendarDayView(date: Calendar.current.date(byAdding: .day, value: 1, to: Date())!, isSelected: false, completionIndicator: .empty)
        CalendarDayView(date: Calendar.current.date(byAdding: .day, value: 2, to: Date())!, isSelected: false, completionIndicator: .empty)
        CalendarDayView(date: Calendar.current.date(byAdding: .day, value: 3, to: Date())!, isSelected: false, completionIndicator: .empty)
    }
    .padding(.horizontal, 8)
    .padding(.vertical, 12)
    .background(Color.blackButtonBGColor)
}
