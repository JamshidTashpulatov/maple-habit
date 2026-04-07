import SwiftUI

/// Tick-mark style ring: rectangular dashes arranged in a circle.
/// Filled dashes are taller & colored; empty dashes are shorter & gray.
/// Fills clockwise from the top (12 o'clock).
struct DashRingProgressView: View {
    var progress: Double          // 0.0 … 1.0
    var activeColor: Color
    var inactiveColor: Color = Color(UIColor.systemGray4).opacity(0.5)
    var totalDashes: Int  = 72
    var diameter: CGFloat = 260

    private var filledCount: Int {
        Int((progress * Double(totalDashes)).rounded())
    }

    var body: some View {
        Canvas { ctx, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let radius = (min(size.width, size.height) / 2) - 14
            let angleStep = (2.0 * Double.pi) / Double(totalDashes)
            // Start at top (−π/2), go clockwise
            let startOffset = -Double.pi / 2

            for i in 0..<totalDashes {
                let angle = startOffset + Double(i) * angleStep
                let isFilled = i < filledCount

                // Dash dimensions vary by state
                let dashW: CGFloat = isFilled ? 3.5 : 2.2
                let dashH: CGFloat = isFilled ? 14  : 8
                let innerR = radius - dashH / 2
                let outerR = radius + dashH / 2

                let cos = CGFloat(Foundation.cos(angle))
                let sin = CGFloat(Foundation.sin(angle))

                let innerPt = CGPoint(x: center.x + innerR * cos, y: center.y + innerR * sin)
                let outerPt = CGPoint(x: center.x + outerR * cos, y: center.y + outerR * sin)

                var path = Path()
                path.move(to: innerPt)
                path.addLine(to: outerPt)

                let color = isFilled ? activeColor : inactiveColor
                ctx.stroke(
                    path,
                    with: .color(color),
                    style: StrokeStyle(lineWidth: dashW, lineCap: .round)
                )
            }
        }
        .frame(width: diameter, height: diameter)
        .animation(.linear(duration: 0.3), value: filledCount)
    }
}

#Preview {
    DashRingProgressView(progress: 0.55, activeColor: Color(hex: "#5BC4F5"))
        .padding(40)
}
