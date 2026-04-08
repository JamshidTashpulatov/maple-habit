import SwiftUI

struct MonthlyCalendarView: View {
    @Binding var displayMonth: Date
    let selectedDate: Date
    let onDateTap: (Date) -> Void
    var dayStatus: ((Date) -> DayStatus)? = nil

    private let calendar: Calendar = {
        var cal = Calendar(identifier: .gregorian)
        cal.firstWeekday = 2
        return cal
    }()

    private let installDay = Calendar.current.startOfDay(for: UserDefaultsStore.appInstallDate)

    private let weekdayLabels = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header

                .padding(.top, 18)
                .padding(.bottom, 14)

            HStack(spacing: 11) {
                ForEach(weekdayLabels, id: \.self) { label in
                    Text(label)
                        .build(color: .weekdayTitleColor, font: .bold(12))
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.bottom, 6)

            VStack(alignment: .leading, spacing: 0) {
                ForEach(weeks(), id: \.self) { week in

                    HStack(spacing: 11) {
                        ForEach(0..<7, id: \.self) { i in
                            if let date = week[i] {
                                circleCell(for: date)
                            } else {
                                Color.clear.frame(maxWidth: .infinity, minHeight: 28)
                            }
                        }
                    }
                    .frame(height: 28)
                    .padding(.bottom, 2)

                    HStack(spacing: 11) {
                        ForEach(0..<7, id: \.self) { i in
                            if let date = week[i] {
                                numberCell(for: date, weekdayIndex: i)
                            } else {
                                Color.clear.frame(maxWidth: .infinity, minHeight: 22)
                            }
                        }
                    }
                    .frame(height: 20)
                    .padding(.bottom, 6)
                }
            }

            .padding(.bottom, 8)
        }
        .padding(.horizontal, 22)
        .frame(maxWidth: .infinity)
        .background(Color.calendarBgColor)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .padding(25)
        .padding(.top, 30)
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            HStack(spacing: 0) {
                Text(monthShort + " ")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(.primary)
                Text(yearString)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Color(UIColor.systemGray2))
            }
            Spacer()
            HStack(spacing: 6) {
                Button { changeMonth(by: -1) } label: {
                    Image("chevronleft")
                        .frame(width: 32, height: 32)
                        .background(Color.chevronBgColor)
                        .cornerRadius(10)
                }
                Button { changeMonth(by: 1) } label: {
                    Image("chevronright")
                        .frame(width: 32, height: 32)
                        .background(Color.chevronBgColor)
                        .cornerRadius(10)
                }
            }
        }
    }

    // MARK: - Circle cell

    private func circleCell(for date: Date) -> some View {
        let isToday = calendar.isDateInToday(date)
        let dayStart = Calendar.current.startOfDay(for: date)
        let todayStart = Calendar.current.startOfDay(for: Date())
        let isPast = dayStart < todayStart
        let isFuture = dayStart > todayStart
        let isBeforeInstall = Calendar.current.startOfDay(for: date) < installDay
        let status = dayStatus?(date) ?? .none

        return Button {
            if !isBeforeInstall { onDateTap(date) }
        } label: {
            ZStack {
                if isBeforeInstall {
                    Circle()
                        .fill(Color(UIColor.systemGray5).opacity(0.4))
                        .frame(width: 28, height: 28)
                        .overlay(
                            Image(systemName: "lock.fill")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(Color(UIColor.systemGray3))
                        )
                } else if isToday {
                    // Current day: highlighted + dashed "in progress"
                    Circle()
                        .fill(Color.black.opacity(0.06))
                        .frame(width: 28, height: 28)
                    Circle()
                        .stroke(
                            Color.black.opacity(0.55),
                            style: StrokeStyle(lineWidth: 1.8, dash: [4, 2])
                        )
                        .frame(width: 28, height: 28)
                } else if isPast && status == .completed {
                    // Completed: maple/leaf icon (same as Statistics view)
                    Circle()
                        .fill(Color.tintGreenColor)
                        .frame(width: 28, height: 28)
                    Image("leaf")
                        .resizable()
                        .renderingMode(.template)
                        .foregroundStyle(.white)
                        .frame(width: 14, height: 14)
                } else if isPast && status == .missed {
                    // Missed: X icon
                    Circle()
                        .fill(Color(UIColor.systemGray5))
                        .frame(width: 28, height: 28)
                    Image(systemName: "xmark")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Color(UIColor.systemGray))
                } else if isPast && status == .partial {
                    // Partial: dashed orange + tick_orange (matches timeline strip language)
                    Circle()
                        .stroke(
                            style: StrokeStyle(
                                lineWidth: 1.8,
                                dash: [4, 2]
                            )
                        )
                        .foregroundStyle(Color.dashedCircleOrangeColor)
                        .frame(width: 28, height: 28)
                    Image("tick_orange")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 12, height: 12)
                } else if isFuture {
                    // Future: empty circle in primary tone
                    Circle()
                        .strokeBorder(Color.black.opacity(0.22), lineWidth: 1.8)
                        .frame(width: 28, height: 28)
                } else {
                    Circle()
                        .fill(Color(UIColor.systemGray5))
                        .frame(width: 28, height: 28)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 28)
        }
        .buttonStyle(.plain)
        .disabled(isBeforeInstall)
    }

    // MARK: - Number cell

    private func numberCell(for date: Date, weekdayIndex: Int) -> some View {
        let isCurrentMonth = calendar.isDate(date, equalTo: displayMonth, toGranularity: .month)
        let dayStart = Calendar.current.startOfDay(for: date)
        let todayStart = Calendar.current.startOfDay(for: Date())
        let isBeforeInstall = dayStart < installDay
        let isToday = calendar.isDateInToday(date)

        let dayNum = calendar.component(.day, from: date)
        return Text("\(dayNum)")
            .font(.bold(13))
            .foregroundStyle(
                isCurrentMonth
                    ? (isBeforeInstall ? Color(UIColor.systemGray3) : (isToday ? .primary : .primary))
                    : Color(UIColor.systemGray3)
            )
            .frame(maxWidth: .infinity, minHeight: 22)
    }

    // MARK: - Helpers

    private var monthShort: String {
        let f = DateFormatter(); f.dateFormat = "MMM"; return f.string(from: displayMonth)
    }
    private var yearString: String {
        let f = DateFormatter(); f.dateFormat = "yyyy"; return f.string(from: displayMonth)
    }

    private func changeMonth(by value: Int) {
        guard let d = calendar.date(byAdding: .month, value: value, to: displayMonth) else { return }
        withAnimation(.easeInOut(duration: 0.2)) { displayMonth = d }
    }

    private func weeks() -> [[Date?]] {
        guard let interval = calendar.dateInterval(of: .month, for: displayMonth) else { return [] }

        let firstDay = interval.start
        let weekday = calendar.component(.weekday, from: firstDay) 
        let offset = (weekday + 5) % 7 

        var allDates: [Date?] = Array(repeating: nil, count: offset)
        var current = firstDay
        while current < interval.end {
            allDates.append(current)
            current = calendar.date(byAdding: .day, value: 1, to: current)!
        }
        while allDates.count % 7 != 0 { allDates.append(nil) }

        return stride(from: 0, to: allDates.count, by: 7).map {
            Array(allDates[$0..<min($0+7, allDates.count)])
        }
    }
}

// MARK: - Preview

#Preview {
    MonthlyCalendarView(
        displayMonth: .constant(Date()),
        selectedDate: Date(),
        onDateTap: { _ in }
    )
    .padding(20)
    .background(Color.white)
}
