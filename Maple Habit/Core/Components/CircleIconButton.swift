import SwiftUI

struct CircleIconButton: View {
    var systemIcon: String
    var bgColor: Color
    var iconColor: Color = .black
    var size: CGFloat = 64
    var iconSize: CGFloat = 24
    
    var body: some View {
        ZStack {
            Circle()
                .fill(bgColor)
                .frame(width: size, height: size)
            
            Image(systemName: systemIcon)
                .font(.system(size: iconSize, weight: .medium))
                .foregroundColor(iconColor)
        }
    }
}


