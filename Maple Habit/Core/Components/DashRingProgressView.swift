import SwiftUI

/// A ring made of individual dash segments that fill up one-by-one based on `progress` (0…1).
struct DashRingProgressView: View {
    /// Progress from 0.0 to 1.0
    var progress: Double
    var activeColor: Color
    var inactiveColor: Color = Color(UIColor.systemGray5)
    var totalDashes: Int = 48
    var diameter: CGFloat = 260
    var dashThickness: CGFloat = 7
    var dashArcDegrees: Double = 5.5   // angular width of each dash
    var gapDegrees: Double = 1.8       // gap between dashes

    private var filledCount: Int {
        Int((progress * Double(totalDashes)).rounded())
    }

    var body: some View {
        ZStack {
            ForEach(0..<totalDashes, id: \.self) { index in
                dashSegment(index: index)
            }
        }
        .frame(width: diameter, height: diameter)
        .animation(.linear(duration: 0.6), value: filledCount)
    }

    @ViewBuilder
    private func dashSegment(index: Int) -> some View {
        let stepDegrees = 360.0 / Double(totalDashes)
        let startAngle = Double(index) * stepDegrees - 90.0
        let endAngle   = startAngle + dashArcDegrees
        let isFilled   = index < filledCount
        let radius     = diameter / 2

        Path { path in
            path.addArc(
                center: CGPoint(x: radius, y: radius),
                radius: radius - dashThickness / 2,
                startAngle: .degrees(startAngle),
                endAngle:   .degrees(endAngle),
                clockwise: false
            )
        }
        .stroke(
            isFilled ? activeColor : inactiveColor,
            style: StrokeStyle(lineWidth: dashThickness, lineCap: .round)
        )
    }
}

#Preview {
    DashRingProgressView(progress: 0.6, activeColor: .orange)
}
