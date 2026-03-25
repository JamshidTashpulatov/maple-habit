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
                        .resizable()
                        .scaledToFit()
                        .frame(width: 28, height: 28)
                }
                Spacer()
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                Spacer()
                Button(action: onNext) {
                    Image("stats-chevronright")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 28, height: 28)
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
