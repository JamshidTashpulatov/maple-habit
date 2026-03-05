import SwiftUI

/// Reusable navigation header with title and prev/next buttons
struct StatNavigationHeader: View {
    let title: String
    var onPrev: () -> Void
    var onNext: () -> Void
    
    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 16, weight: .bold))
            Spacer()
            HStack(spacing: 6) {
                Button(action: onPrev) {
                    Image("stats-chevronleft")
                }
                Button(action: onNext) {
                    Image("stats-chevronright")
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
        }
    }
}
