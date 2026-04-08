import SwiftUI

struct CalendarStripView: View {
    let selectedDate: Date
    let onDateTap: (Date) -> Void
    var dayStatus: ((Date) -> DayStatus)? = nil

    private static let startOffset = -3650
    private static let endOffset   =  3650

    private let today = Calendar.current.startOfDay(for: Date())
    private let installDay = Calendar.current.startOfDay(for: UserDefaultsStore.appInstallDate)

    private func date(at offset: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: offset, to: today) ?? today
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 0) {
                    ForEach(Self.startOffset...Self.endOffset, id: \.self) { offset in
                        let date = date(at: offset)
                        let isBeforeInstall = Calendar.current.startOfDay(for: date) < installDay
                        CalendarDayView(
                            date: date,
                            isSelected: Calendar.current.isDate(date, inSameDayAs: selectedDate),
                            completionIndicator: isBeforeInstall ? .disabled : indicator(for: date)
                        )
                        .id(offset)
                        .allowsHitTesting(!isBeforeInstall)
                        .onTapGesture {
                            if !isBeforeInstall { onDateTap(date) }
                        }
                    }
                }
            }
            .onAppear {
                proxy.scrollTo(0, anchor: .center)
            }
        }
    }

    // MARK: - Helpers

    private func indicator(for date: Date) -> CalendarDayView.CompletionIndicator {
        let day = Calendar.current.startOfDay(for: date)

        if day == today {
            if let status = dayStatus?(date) {
                return mapStatus(status, isToday: true)
            }
            return .today
        } else if day > today {
            return .empty
        } else {
            let status = dayStatus?(date) ?? .none
            return mapStatus(status, isToday: false)
        }
    }

    private func mapStatus(_ status: DayStatus, isToday: Bool) -> CalendarDayView.CompletionIndicator {
        switch status {
        case .completed: return .completed
        case .partial:   return .skipped
        case .missed:    return .missed
        case .none:      return isToday ? .today : .empty
        }
    }
}

// MARK: - Preview

#Preview {
    CalendarStripView(
        selectedDate: Date(),
        onDateTap: { _ in }
    )
    .padding(.vertical, 12)
    .background(Color(red: 0.11, green: 0.11, blue: 0.11))
}
