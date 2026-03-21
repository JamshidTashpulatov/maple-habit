import SwiftUI

struct PersonalizationModal: View {
    let onStart: () -> Void
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
            
            VStack {
                Spacer()
                
                VStack(spacing: 24) {
                    // Icon
                    ZStack {
                        Image("emptyviewicon")
                    }
                    .padding(.top, 50)
                    
                    VStack(spacing: 8) {
                        Text("Lets personalize\nyour habits")
                            .font(.system(size: 24, weight: .semibold, design: .rounded))
                            .foregroundColor(.black)
                            .multilineTextAlignment(.center)
                        
                        Text("Answer a few quick questions so we can\nsuggest the right habits just for you.")
                            .font(.system(size: 15, weight: .regular, design: .rounded))
                            .foregroundColor(.secondaryTextColor.opacity(0.6))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                    }
                    .padding(.top, 16)
                    
                    Button(action: onStart) {
                        Text("Start")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color.grayButtonColor.opacity(0.12))
                            .cornerRadius(30)
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 36)
                }
                .background(Color.white)
                .clipShape(RoundedCorner(radius: 32))
                .shadow(color: Color.black.opacity(0.15), radius: 20, x: 0, y: -10)
                .padding(.horizontal, 20)
            }
        }
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
}

#Preview {
    PersonalizationModal(onStart: {})
}
