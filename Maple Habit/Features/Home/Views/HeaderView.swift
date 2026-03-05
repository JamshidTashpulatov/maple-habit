import SwiftUI

/// Тёмный хедер: логотип + дата, текст с привычками и стриками, полоска календаря
struct HeaderView: View {
    let habitCount: Int
    let streakCount: Int
    let selectedDate: Date
    let isExpanded: Bool
    let onDateTap: (Date) -> Void
    var onCalendarTap: (() -> Void)? = nil
    var dayStatus: ((Date) -> DayStatus)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            topBar
                .padding(.bottom, 24)

            // Скрываются при expanded — остаётся только topBar
            if !isExpanded {
                statsText

                CalendarStripView(
                    selectedDate: selectedDate,
                    onDateTap: onDateTap,
                    dayStatus: dayStatus
                )
                .frame(height: 150)
            }
        }
        .padding(.top, 8)
        .padding(.bottom, isExpanded ? 8 : 20)
    }

    // MARK: - Subviews

    private var topBar: some View {
        HStack {
            // Logo
            ZStack {
               Image("greenstreak")
            }

            Spacer()

            // Date button
            Button {
                onCalendarTap?()
            } label: {
                HStack(spacing: 6) {
                    Text(selectedDate.formatted(.dateTime.day().month(.wide)))
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white)

                    Image(systemName: "chevron.down")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.7))
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 15)
                .background(Color.white.opacity(0.1))
                .clipShape(Capsule())
            }
        }
        .padding(.horizontal, 20)
    }

    private var statsText: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Text("You have")
                    .foregroundStyle(Color.white.opacity(0.6))

                Image("calendar")

                Text("\(habitCount) habits")
                    .foregroundStyle(.white)
            }

            HStack(spacing: 6) {
                Text("and")
                    .foregroundStyle(Color.white.opacity(0.6))

                Image("streak")

                Text("\(streakCount) streaks")
                    .foregroundStyle(.white)

                Text("today")
                    .foregroundStyle(Color.white.opacity(0.6))
            }
        }
        .font(.system(size: 24, weight: .bold))
        .padding(.horizontal, 20)
    }
}

#Preview {
        HeaderView(
            habitCount: 8,
            streakCount: 12,
            selectedDate: Date(),
            isExpanded: false,
            onDateTap: { _ in }
        )
    .background(Color(red: 0.05, green: 0.05, blue: 0.15))
}
