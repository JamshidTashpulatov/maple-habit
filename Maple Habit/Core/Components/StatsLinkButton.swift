import SwiftUI

struct StatsLinkButton: View {
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text("Habits Stats")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(.black)
                .frame(maxWidth: .infinity, alignment: .center)
        }
        .padding(.top, 9)
    }
}
