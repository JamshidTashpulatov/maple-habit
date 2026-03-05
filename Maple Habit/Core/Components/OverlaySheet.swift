import SwiftUI

struct OverlaySheet<Content: View>: View {
    @Binding var isPresented: Bool
    var alignment: Alignment = .bottom
    var cornerRadius: CGFloat = 32
    var horizontalPadding: CGFloat = 20
    @ViewBuilder var content: () -> Content
    
    var body: some View {
        ZStack(alignment: alignment == .bottom ? .bottom : .center) {
            Color.overlayColor
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation { isPresented = false }
                }
            
            VStack(spacing: 0) {
                content()
            }
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .padding(.horizontal, horizontalPadding)
            .if(alignment == .bottom) { view in
                view.padding(.bottom, 16)
            }
        }
    }
}
