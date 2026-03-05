import SwiftUI

struct CompletionModal: View {
    var image: String = "settings-claps"
    var title: String = "You did it!"
    var subtitle: String = "Small wins grow into big change.\nOne day at a time."
    var buttonTitle: String = "Keep going"
    var action: () -> Void
    
    var body: some View {
        ZStack {
            Color.overlayColor
                .ignoresSafeArea()
            
            VStack(spacing: 16) {
                Image(image)
                    .font(.system(size: 40))
                
                Text(title)
                    .font(.system(size: 20, weight: .bold))
                
                Text(subtitle)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(UIColor.systemGray))
                    .multilineTextAlignment(.center)
                
                FullWidthButton(title: buttonTitle, style: .secondary, action: action)
                    .padding(.top, 16)
            }
            .padding(32)
            .background(Color.white)
            .cornerRadius(32)
            .padding(.horizontal, 40)
        }
    }
}
