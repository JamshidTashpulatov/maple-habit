import SwiftUI

typealias VoidBlock = () -> Void
typealias Closure<T> = (T) -> ()
typealias AClosure<A, B> = (A, B) -> ()


struct HeaderView: View, Equatable {
    @ObservedObject private var customization = CustomizationStore.shared
    let habitCount: Int
    let streakCount: Int
    let selectedDate: Date
    let isExpanded: Bool
    var isSubscribed: Bool
    let onDateTap: (Date) -> Void
    var onCalendarTap: (() -> Void)? = nil
    var dayStatus: ((Date) -> DayStatus)? = nil
    var onTapPaywall: VoidBlock?

    static func == (lhs: HeaderView, rhs: HeaderView) -> Bool {
        lhs.habitCount == rhs.habitCount &&
        lhs.streakCount == rhs.streakCount &&
        lhs.selectedDate == rhs.selectedDate &&
        lhs.isExpanded == rhs.isExpanded
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            topBar
                .padding(.bottom, 24)

            VStack(alignment: .leading, spacing: 0) {
                statsText

                CalendarStripView(
                    selectedDate: selectedDate,
                    onDateTap: onDateTap,
                    dayStatus: dayStatus
                )
                .frame(height: 150)
            }
            .frame(height: isExpanded ? 0 : nil, alignment: .top)
            .opacity(isExpanded ? 0 : 1)
            .clipped()
        }
        .padding(.top, 8)
        .padding(.bottom, isExpanded ? 8 : 20)
    }

    // MARK: - Subviews

    private var topBar: some View {
        HStack {

            if !isSubscribed {
                Button {
                    onTapPaywall?()
                } label: {
                    Image("greenstreak")
                }
            }
            

            Spacer()

            Button {
                onCalendarTap?()
            } label: {
                HStack(spacing: 6) {
                    Text(selectedDate.formatted(.dateTime.day().month(.wide)))
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white)

                    Image(systemName: "chevron.down")
                        .font(.system(size: 18, weight: .semibold))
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
            isSubscribed: false,
            onDateTap: { _ in }
        )
    .background(Color(red: 0.05, green: 0.05, blue: 0.15))
}
