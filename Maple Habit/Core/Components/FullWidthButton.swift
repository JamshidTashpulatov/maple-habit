import SwiftUI

enum FullWidthButtonStyle {
    case primary    // black bg, white text
    case secondary  // gray bg, black text
    case green      // green bg, green text
    case destructive // red bg, white text
    
    var backgroundColor: Color {
        switch self {
        case .primary: return .black
        case .secondary: return .settingsRowColor
        case .green: return .primaryButtonColor
        case .destructive: return .destructiveRedColor
        }
    }
    
    var foregroundColor: Color {
        switch self {
        case .primary: return .white
        case .secondary: return .black
        case .green: return .primaryButtonTitleColor
        case .destructive: return .white
        }
    }
}

struct FullWidthButton: View {
    let title: String
    var style: FullWidthButtonStyle = .secondary
    var height: CGFloat = 56
    var cornerRadius: CGFloat = 28
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(style.foregroundColor)
                .frame(maxWidth: .infinity)
                .frame(height: height)
                .background(style.backgroundColor)
                .cornerRadius(cornerRadius)
        }
    }
}
