import SwiftUI

struct DragIndicator: View {
    var body: some View {
        Capsule()
            .fill(Color.dragIndicatorColor)
            .frame(width: 40, height: 5)
    }
}
