import SwiftUI

/// 3D-style text used in HabitStatsShareView
struct Text3D: View {
    let text: String
    let color: Color
    let depth: Int
    
    private var numFont: Font {
        .system(size: 97, weight: .black, design: .rounded)
    }
    
    var body: some View {
        ZStack {
            Text(text)
                .font(numFont)
                .tracking(-2.46)
                .foregroundColor(color)
                .brightness(-0.15)
                .overlay(
                    Text(text)
                        .font(numFont)
                        .tracking(-2.46)
                        .foregroundColor(color)
                        .brightness(0.15)
                        .offset(y: -3)
                        .mask(
                            Text(text)
                                .font(numFont)
                                .tracking(-2.46)
                        )
                )
        }
    }
}
