import SwiftUI

struct PersonalizationSuccessView: View {
    let onGoHome: () -> Void
    @State private var showWave = false
    
    var body: some View {
        VStack {
            Spacer()
            
            VStack(spacing: 32) {
                // Success Icon
                Text("👋")
                    .font(.system(size: 60))
                    .scaleEffect(showWave ? 1.1 : 1.0)
                    .rotationEffect(.degrees(showWave ? 10 : -10))
                    .padding(.top, 40)
                    .onAppear {
                        withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) {
                            showWave = true
                        }
                    }
                
                VStack(spacing: 12) {
                    Text("You're all set")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(.black)
                    
                    Text("We've picked a few habits to help you grow. Ready to start?")
                        .font(.system(size: 15, weight: .medium, design: .rounded))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }
                
                // Go to Home Button
                Button(action: onGoHome) {
                    Text("Go to home")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            Capsule()
                                .fill(Color.gray.opacity(0.12))
                        )
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 36)
            }
            .background(Color.white)
            .clipShape(RoundedCorner(radius: 32))
            .padding(.horizontal, 20)
            .shadow(color: Color.black.opacity(0.15), radius: 20, x: 0, y: -10)
            .padding(.bottom, 36)
        }
    }
}

#Preview {
    PersonalizationSuccessView(onGoHome: {})
}
