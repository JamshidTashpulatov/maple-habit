import SwiftUI

/// Tick-mark style ring: rectangular dashes arranged in a circle.
/// All dashes same size; filled ones are colored, empty ones are gray.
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
            let radius = (min(size.width, size.height) / 2) - 16
            let angleStep = (2.0 * Double.pi) / Double(totalDashes)
            let startOffset = -Double.pi / 2

            let dashW: CGFloat = 3.0
            let dashH: CGFloat = 10.0

            for i in 0..<totalDashes {
                let angle = startOffset + Double(i) * angleStep
                let isFilled = i < filledCount

                let cosA = CGFloat(Foundation.cos(angle))
                let sinA = CGFloat(Foundation.sin(angle))

                let innerR = radius - dashH / 2
                let outerR = radius + dashH / 2

                let innerPt = CGPoint(x: center.x + innerR * cosA, y: center.y + innerR * sinA)
                let outerPt = CGPoint(x: center.x + outerR * cosA, y: center.y + outerR * sinA)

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
    }
}

#Preview {
    DashRingProgressView(progress: 0.55, activeColor: Color(hex: "#5BC4F5"))
        .padding(40)
}
