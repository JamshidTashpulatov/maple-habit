import SwiftUI

struct SegmentedPicker<T: Hashable>: View {
    let options: [T]
    @Binding var selected: T
    var label: (T) -> String
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(options, id: \.self) { option in
                Button {
                    withAnimation { selected = option }
                } label: {
                    Text(label(option))
                        .font(.system(size: 14, weight: selected == option ? .semibold : .regular))
                        .foregroundColor(selected == option ? .black : Color(UIColor.systemGray))
                        .frame(maxWidth: .infinity)
                        .frame(height: 40)
                        .background(selected == option ? Color.white : Color.clear)
                        .cornerRadius(20)
                        .shadow(
                            color: selected == option ? .black.opacity(0.05) : .clear,
                            radius: 2, x: 0, y: 1
                        )
                }
            }
        }
        .padding(4)
        .background(Color.settingsRowColor)
        .cornerRadius(24)
    }
}
