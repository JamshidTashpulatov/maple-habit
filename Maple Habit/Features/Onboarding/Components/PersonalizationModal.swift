import SwiftUI

struct PersonalizationModal: View {
    let onStart: () -> Void
    @State private var contentAppeared = false

    var body: some View {
        ZStack {
            Color.black.opacity(contentAppeared ? 0.4 : 0.0)
                .ignoresSafeArea()
                .animation(.easeOut(duration: 0.35), value: contentAppeared)

            VStack {
                Spacer()
                modalCard
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) {
                contentAppeared = true
            }
        }
    }

    @ViewBuilder
    private var modalCard: some View {
        VStack(spacing: 24) {
            ZStack { Image("emptyviewicon") }
                .padding(.top, 50)
                .scaleEffect(contentAppeared ? 1.0 : 0.8)
                .opacity(contentAppeared ? 1.0 : 0.0)

            textSection

            startButton
        }
        .background(Color.white)
        .clipShape(RoundedCorner(radius: 32))
        .shadow(color: Color.black.opacity(0.15), radius: 20, x: 0, y: -10)
        .padding(.horizontal, 20)
        .offset(y: contentAppeared ? 0 : 60)
        .opacity(contentAppeared ? 1 : 0)
    }

    @ViewBuilder
    private var textSection: some View {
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
        .offset(y: contentAppeared ? 0 : 12)
        .opacity(contentAppeared ? 1 : 0)
        .animation(.spring(response: 0.38, dampingFraction: 0.8).delay(0.06), value: contentAppeared)
    }

    @ViewBuilder
    private var startButton: some View {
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
        .offset(y: contentAppeared ? 0 : 16)
        .opacity(contentAppeared ? 1 : 0)
        .animation(.spring(response: 0.38, dampingFraction: 0.8).delay(0.10), value: contentAppeared)
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

#Preview {
    PersonalizationModal(onStart: {})
}
