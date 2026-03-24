import SwiftUI

struct IconSelectorView: View {
    @Binding var selectedIcon: String
    @Binding var selectedColor: Color
    @Binding var isPresented: Bool
    var onShowPicker: () -> Void

    private let icons: [[String]] = [
        ["icon-moon", "icon-sun", "icon-cake", "icon-sale", "icon-saturn"],
        ["icon-leaf", "icon-bigtree", "icon-fire", "icon-star", "icon-bus"],
        ["icon-bicycle", "icon-ufo", "icon-treadmill", "icon-airplane", "icon-wheel"],
        ["icon-phone", "icon-comet", "icon-tree", "icon-home", "icon-mouse"],
        ["icon-rain", "icon-idea", "icon-tram", "icon-stream", "icon-tags"]
    ]

    private let colorPresets: [Color] = [
        Color.defaultHabitColor,
        Color.iconBlack,
        Color.selectedDateColor,
        Color.iconSteelBlue,
        Color.tintGreenColor,
        Color.iconHotPink,
        Color.iconOrange,
        Color.iconViolet,
    ]

    var body: some View {
        VStack(spacing: 0) {

            ZStack {
                Text("Select icon")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.primary)

                HStack {
                    Button {
                        isPresented = false
                    } label: {
                        Image("xmark")
                            .frame(width: 44, height: 44)
                            .background(Color.xmarkBgColor)
                            .cornerRadius(100)
                            .shadow(color: .black.opacity(0.05), radius: 8, y: 2)
                    }
                    Spacer()
                    Button {
                        isPresented = false
                    } label: {
                        Image("checkmarkwhite")
                            .frame(width: 44, height: 44)
                            .background(Color.checkmarkBgColor)
                            .cornerRadius(100)
                            .shadow(color: .black.opacity(0.05), radius: 8, y: 2)

                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 20)
            .padding(.bottom, 20)

            Circle()
                .fill(
                    LinearGradient(
                        colors: [selectedColor.opacity(0.7), selectedColor],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 91, height: 91)
                .shadow(color: selectedColor.opacity(0.4), radius: 12, y: 6)
                .overlay {
                    Image(selectedIcon)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 36, height: 36)
                        .foregroundStyle(.white)
                }
                .padding(.bottom, 31)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    ForEach(icons.indices, id: \.self) { row in
                        HStack(spacing: 12) {
                            ForEach(icons[row], id: \.self) { icon in
                                Button {
                                    selectedIcon = icon
                                } label: {
                                    ZStack {
                                        Circle()
                                            .fill(selectedIcon == icon
                                                ? selectedColor
                                                : Color(UIColor.systemGray5))
                                            .frame(width: 52, height: 52)
                                        Image(icon)
                                            .renderingMode(.template)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 24, height: 24)
                                            .foregroundStyle(selectedIcon == icon ? .white : Color(UIColor.systemGray))
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
            }
            .frame(maxHeight: 340)

            ColorPickerRow(
                selectedColor: $selectedColor,
                presets: colorPresets.map { ($0, String(describing: $0)) },
                onShowPicker: onShowPicker
            )
            .padding(.horizontal, 24)
            .padding(.vertical, 24)
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
        .padding(.horizontal, 20)
        .padding(.vertical, 20)
    }
}

#Preview {
    IconSelectorView(selectedIcon: .constant("icon-moon"), selectedColor: .constant(.black), isPresented: .constant(true), onShowPicker: {})
        .background(.black)
}
