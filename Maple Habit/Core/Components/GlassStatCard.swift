import SwiftUI

/// Glassmorphic stat card with dark tinted background
struct GlassStatCard<Content: View>: View {
    var bgColor: Color
    var cornerRadius: CGFloat = 18
    @ViewBuilder var content: () -> Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(bgColor.brightness(-0.2))
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }
}
