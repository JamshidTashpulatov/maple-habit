import SwiftUI

struct StatNavigationHeader: View {
    let title: String
    var onPrev: () -> Void
    var onNext: () -> Void

    var body: some View {
        HStack {
            HStack {
                Button(action: onPrev) {
                    Image("stats-chevronleft")
                }
                Spacer()
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                Spacer()
                Button(action: onNext) {
                    Image("stats-chevronright")
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
        }
    }
}

#Preview {
    StatNavigationHeader(title: "hello", onPrev: {}, onNext: {})
}
