import SwiftUI

struct CloseButton: View {
    var size: CGFloat = 44
    var style: CloseButtonStyle = .shadow
    var action: () -> Void
    
    enum CloseButtonStyle {
        case shadow  // white bg with shadow (AddHabit, Templates)
        case flat    // gray bg without shadow (HabitTracker)
    }
    
    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.system(size: size == 44 ? 16 : 14, weight: .bold))
                .foregroundColor(.black)
                .frame(width: size, height: size)
                .background(style == .shadow ? Color.xmarkBgColor : Color.grayColor2)
                .clipShape(Circle())
                .if(style == .shadow) { view in
                    view.shadow(color: .black.opacity(0.05), radius: 8, y: 2)
                }
        }
    }
}

// Conditional modifier helper
extension View {
    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
}
