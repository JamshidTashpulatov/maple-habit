import SwiftUI

struct StreakBadge: View {
    let streakCount: Int
    var size: CGFloat = 170

    var body: some View {
        ZStack {
            Image("habit-streak-badge")
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)

            VStack(spacing: 4) {
                Text("\(streakCount)")
                    .font(.system(size: size * 0.35, weight: .bold))
                    .foregroundColor(.white)
                Text(Date().formatted(.dateTime.month(.abbreviated)).uppercased())
                    .font(.system(size: size * 0.088, weight: .bold))
                    .foregroundColor(.white)
            }
            .padding(.top, size * 0.1)
        }
    }
}
