import SwiftUI

/// Bottom sheet с месячным календарём и статистикой
struct DatePickerSheetView: View {
    @Binding var isPresented: Bool
    @Binding var selectedDate: Date

    let habitCount: Int
    let streakCount: Int
    var dayStatus: ((Date) -> DayStatus)? = nil

    @State private var displayMonth: Date = Date()

    var body: some View {
        VStack(spacing: 0) {
            // Drag handle
            DragIndicator()
                .padding(.top, 12)
                .padding(.bottom, 15)

            StatNavigationHeader(
                title: monthName,
                onPrev: { changeMonth(by: -1) },
                onNext: { changeMonth(by: 1) }
            )
            .padding(.horizontal, 20)
            .padding(.bottom, 35)

            // Статистика
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .center, spacing: 5) {
                    Text("\(habitCount)")
                        .font(.system(size: 62, weight: .semibold))
                        .foregroundStyle(Color.todayBlueColor)
                        .kerning(-1.56)

                    VStack(alignment: .leading, spacing: 0) {
                        Text("built habits")
                            .font(.system(size: 24, weight: .semibold))
                            .kerning(-1.09)
                        Text("this month")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundStyle(.secondary)
                            .kerning(-1.09)
                    }
                }

                HStack(alignment: .center, spacing: 5) {
                    Text("\(streakCount)")
                        .font(.system(size: 62, weight: .bold))
                        .foregroundStyle(Color.selectedDateColor)
                        .kerning(-1.56)
                    
                    VStack(alignment: .leading, spacing: 0) {
                        Text("streaks this")
                            .font(.system(size: 24, weight: .semibold))
                            .kerning(-1.09)
                        Text("month")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundStyle(.secondary)
                            .kerning(-1.09)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)

            // Месячная сетка
            MonthlyCalendarView(
                displayMonth: $displayMonth,
                selectedDate: selectedDate,
                onDateTap: { date in
                    selectedDate = date
                    isPresented = false
                },
                dayStatus: dayStatus
            )

            Spacer(minLength: 32)
        }
        .background(Color.white)
    }

    // MARK: - Helpers

    private var monthName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM"
        return formatter.string(from: displayMonth)
    }

    private func changeMonth(by value: Int) {
        guard let newDate = Calendar.current.date(byAdding: .month, value: value, to: displayMonth) else { return }
        withAnimation(.easeInOut(duration: 0.2)) {
            displayMonth = newDate
        }
    }
}

// MARK: - Preview

#Preview {
    DatePickerSheetView(
        isPresented: .constant(true),
        selectedDate: .constant(Date()),
        habitCount: 14,
        streakCount: 12
    )
}
