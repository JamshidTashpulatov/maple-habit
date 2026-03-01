import SwiftUI

/// Горизонтально скроллируемая полоска дней — «бесконечный» скролл
struct CalendarStripView: View {
    let selectedDate: Date
    let onDateTap: (Date) -> Void
    var dayStatus: ((Date) -> DayStatus)? = nil

    // 20 лет: -3650 … +3650 дней. LazyHStack рендерит только видимые ячейки.
    private static let startOffset = -3650
    private static let endOffset   =  3650

    private let today = Calendar.current.startOfDay(for: Date())

    private func date(at offset: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: offset, to: today) ?? today
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 0) {
                    ForEach(Self.startOffset...Self.endOffset, id: \.self) { offset in
                        let date = date(at: offset)
                        CalendarDayView(
                            date: date,
                            isSelected: Calendar.current.isDate(date, inSameDayAs: selectedDate),
                            completionIndicator: indicator(for: date)
                        )
                        .id(offset)
                        .onTapGesture {
                            onDateTap(date)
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
            // Сегодня — показываем текущий прогресс
            if let status = dayStatus?(date) {
                return mapStatus(status, isToday: true)
            }
            return .today
        } else if day > today {
            // Будущее — пустой кружок
            return .empty
        } else {
            // Прошлое — берём данные из ViewModel
            let status = dayStatus?(date) ?? .none
            return mapStatus(status, isToday: false)
        }
    }

    private func mapStatus(_ status: DayStatus, isToday: Bool) -> CalendarDayView.CompletionIndicator {
        switch status {
        case .completed: return .completed  // зелёный с галочкой
        case .partial:   return .skipped    // жёлтый пунктир с галочкой
        case .missed:    return .empty      // пустой кружок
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
