import SwiftUI

enum FullWidthButtonStyle {
    case primary
    case secondary
    case green
    case destructive 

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
    var image: ImageResource?
    var isLoading = false
    var height: CGFloat = 56
    var cornerRadius: CGFloat = 28
    var action: () -> Void

    var body: some View {
           Button(action: {
               if !isLoading {
                   action()
               }
           }) {
               ZStack {
                   
            
                   HStack(spacing: 9) {
                       if isLoading {
                           ProgressView()
                               .progressViewStyle(.circular)
                               .tint(.white)
                       } else {
                           if let image = image {
                               Image(image)
                           }
                           Text(title)
                               .font(.system(size: 16, weight: .bold))
                               .foregroundColor(style.foregroundColor)
                       }
                       
                   }
               }
               .frame(maxWidth: .infinity)
               .frame(height: height)
               .background(style.backgroundColor)
               .cornerRadius(cornerRadius)
           }
           .disabled(isLoading)
       }
}
