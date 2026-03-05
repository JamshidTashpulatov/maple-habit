import SwiftUI

/// Simple horizontal dashed line shape
struct Line: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: 0))
        path.addLine(to: CGPoint(x: rect.width, y: 0))
        return path
    }
}

/// Rounded polygon shape (e.g. pentagon for streak badge)
struct RoundedPolygonShape: Shape {
    var sides: Int
    var cornerRadius: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let validSides = max(3, sides)
        let center = CGPoint(x: rect.width / 2, y: rect.height / 2)
        let radius = min(rect.width, rect.height) / 2
        let angle = (Double.pi * 2) / Double(validSides)
        let offset = Double.pi / 2

        var vertices: [CGPoint] = []
        for i in 0..<validSides {
            let currentAngle = Double(i) * angle - offset
            let x = center.x + radius * CGFloat(cos(currentAngle))
            let y = center.y + radius * CGFloat(sin(currentAngle))
            vertices.append(CGPoint(x: x, y: y))
        }

        for i in 0..<vertices.count {
            let current = vertices[i]
            let previous = vertices[(i - 1 + vertices.count) % vertices.count]
            let next = vertices[(i + 1) % vertices.count]

            let v1 = CGPoint(x: previous.x - current.x, y: previous.y - current.y)
            let v2 = CGPoint(x: next.x - current.x, y: next.y - current.y)

            let len1 = sqrt(v1.x * v1.x + v1.y * v1.y)
            let len2 = sqrt(v2.x * v2.x + v2.y * v2.y)

            let norm1 = CGPoint(x: v1.x / len1, y: v1.y / len1)
            let norm2 = CGPoint(x: v2.x / len2, y: v2.y / len2)

            let maxRadius = min(len1, len2) / 2
            let safeRadius = min(cornerRadius, maxRadius)

            let startRounded = CGPoint(x: current.x + norm1.x * safeRadius, y: current.y + norm1.y * safeRadius)
            let endRounded = CGPoint(x: current.x + norm2.x * safeRadius, y: current.y + norm2.y * safeRadius)

            if i == 0 {
                path.move(to: startRounded)
            } else {
                path.addLine(to: startRounded)
            }
            path.addQuadCurve(to: endRounded, control: current)
        }

        path.closeSubpath()
        return path
    }
}

/// Starburst (ray) shape for decorative backgrounds
struct StarburstShape: Shape {
    var rays: Int
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let maxRadius = max(rect.width, rect.height)
        let angleStep = .pi * 2.0 / Double(rays)
        
        for i in 0..<rays {
            if i % 2 == 0 {
                let startAngle = angleStep * Double(i)
                let endAngle = angleStep * Double(i + 1)
                
                path.move(to: center)
                path.addLine(to: CGPoint(
                    x: center.x + CGFloat(cos(startAngle)) * maxRadius,
                    y: center.y + CGFloat(sin(startAngle)) * maxRadius
                ))
                path.addLine(to: CGPoint(
                    x: center.x + CGFloat(cos(endAngle)) * maxRadius,
                    y: center.y + CGFloat(sin(endAngle)) * maxRadius
                ))
                path.closeSubpath()
            }
        }
        return path
    }
}

/// Wavy circle shape used in LogHabitView
struct WaveCircleShape: Shape {
    var waves: Int = 24
    var waveHeight: CGFloat = 8

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2 - waveHeight

        for i in 0..<360 {
            let angle = Angle(degrees: Double(i))
            let waveOffset = waveHeight * sin(Double(waves) * angle.radians)
            let r = radius + waveOffset
            
            let x = center.x + r * cos(angle.radians)
            let y = center.y + r * sin(angle.radians)
            
            if i == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }
        path.closeSubpath()
        return path
    }
}
