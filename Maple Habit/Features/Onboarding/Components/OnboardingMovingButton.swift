import SwiftUI

struct OnboardingMovingButton: View {
    let currentPage: Int
    let totalPages: Int
    let action: () -> Void
    
    @Namespace private var animation
    
    var body: some View {
        HStack(spacing: 12) {
            ForEach(0..<totalPages, id: \.self) { index in
                Group {
                    if index == currentPage {
                        Button(action: action) {
                            Text("Continue")
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 55)
                                .background(
                                    Capsule()
                                        .fill(Color.blackButtonBGColor)
                                        .matchedGeometryEffect(id: "indicator", in: animation)
                                )
                        }
                    } else {
                        Circle()
                            .fill(Color.black.opacity(0.06)) // Visible on grayColor3
                            .frame(width: 31, height: 31)
                            .background(
                                Capsule()
                                    .fill(Color.clear)
                                    .matchedGeometryEffect(id: "indicator", in: animation, isSource: false)
                            )
                    }
                }
            }
        }
        .padding(.horizontal, 24)
        
        .animation(.spring(response: 0.6, dampingFraction: 0.8, blendDuration: 0), value: currentPage)
    }
}




#Preview {
    VStack {
        OnboardingMovingButton(currentPage: 0, totalPages: 3, action: {})
        OnboardingMovingButton(currentPage: 1, totalPages: 3, action: {})
        OnboardingMovingButton(currentPage: 2, totalPages: 3, action: {})
    }
    .background(Color.gray.opacity(0.1))
}
