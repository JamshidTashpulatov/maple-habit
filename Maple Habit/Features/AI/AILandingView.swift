import SwiftUI

struct AILandingView: View {
    @Binding var isPresented: Bool
    var onGetStarted: (() -> Void)? = nil
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation {
                        isPresented = false
                    }
                }
            
            VStack(spacing: 0) {
                Capsule()
                    .fill(Color.dragIndicatorColor)
                    .frame(width: 50, height: 4)
                    .padding(.top, 16)
                    .padding(.bottom, 36)
                
                // Use gradient placeholder if no exact image is found
                Image("ai-landing-circle")
                    .padding(.bottom, 20)
                
                Image("ai-landing-text")
                    .padding(.bottom, 8)
                
                Text("Ask whatever lets help you build your\nhabits to its absolute best")
                    .font(.system(size: 13, weight: .regular))
                    .foregroundColor(Color.black.opacity(0.5))
                    .multilineTextAlignment(.center)
                    .padding(.bottom, 43)
                
                Button {
                    // Get Started Action
                    withAnimation {
                        isPresented = false
                        onGetStarted?()
                    }
                } label: {
                    Text("Get Started")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.black)
                        .clipShape(Capsule())
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 26)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 40, style: .continuous))
            .padding(.horizontal, 20)
        }
    }
}

#Preview {
    AILandingView(isPresented: .constant(true))
}
