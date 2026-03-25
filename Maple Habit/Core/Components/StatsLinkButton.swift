import SwiftUI

struct StatsLinkButton: View {
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image("share")
                    .resizable()
                    .renderingMode(.template)
                    .frame(width: 14, height: 14)
                Text("Share")
                    .font(.system(size: 13, weight: .bold))
            }
            .foregroundColor(.black)
            .frame(maxWidth: .infinity, alignment: .center)
        }
        .padding(.top, 9)
    }
}
