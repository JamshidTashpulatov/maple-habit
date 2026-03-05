import SwiftUI

/// Reusable streak badge (pentagon with streak count)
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
                    .foregroundColor(streakCount > 0 ? Color.streakGreenColor : Color(UIColor.systemGray3))
                
                Text("JAN")
                    .font(.system(size: size * 0.088, weight: .bold))
                    .foregroundColor(streakCount > 0 ? Color.streakGreenColor : Color(UIColor.systemGray3))
            }
            .padding(.top, size * 0.1)
        }
    }
}
