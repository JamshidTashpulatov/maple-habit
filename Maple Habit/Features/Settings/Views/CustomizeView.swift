import SwiftUI

// MARK: - App Icon Model

struct AppIconOption: Identifiable {
    let id: String          // alternateIconName (nil string = default)
    let displayName: String
    let systemSymbol: String
    let bgColor: Color
    let isDefault: Bool
}

// MARK: - App Icon Picker Sheet

struct AppIconPickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var currentIcon: String? = UIApplication.shared.alternateIconName

    private let icons: [AppIconOption] = [
        AppIconOption(id: "default",   displayName: "Default",   systemSymbol: "leaf.fill",            bgColor: Color(red: 0.20, green: 0.78, blue: 0.35), isDefault: true),
        AppIconOption(id: "dark",      displayName: "Dark",      systemSymbol: "leaf.fill",            bgColor: Color(red: 0.08, green: 0.08, blue: 0.10), isDefault: false),
        AppIconOption(id: "midnight",  displayName: "Midnight",  systemSymbol: "moon.stars.fill",      bgColor: Color(red: 0.10, green: 0.08, blue: 0.28), isDefault: false),
        AppIconOption(id: "forest",    displayName: "Forest",    systemSymbol: "tree.fill",            bgColor: Color(red: 0.08, green: 0.28, blue: 0.14), isDefault: false),
        AppIconOption(id: "sunset",    displayName: "Sunset",    systemSymbol: "sun.horizon.fill",     bgColor: Color(red: 0.90, green: 0.38, blue: 0.10), isDefault: false),
        AppIconOption(id: "rose",      displayName: "Rose",      systemSymbol: "heart.fill",           bgColor: Color(red: 0.88, green: 0.22, blue: 0.44), isDefault: false),
        AppIconOption(id: "ocean",     displayName: "Ocean",     systemSymbol: "drop.fill",            bgColor: Color(red: 0.10, green: 0.48, blue: 0.90), isDefault: false),
        AppIconOption(id: "lavender",  displayName: "Lavender",  systemSymbol: "sparkles",             bgColor: Color(red: 0.55, green: 0.25, blue: 0.92), isDefault: false),
        AppIconOption(id: "gold",      displayName: "Gold",      systemSymbol: "star.fill",            bgColor: Color(red: 0.82, green: 0.62, blue: 0.10), isDefault: false),
    ]

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 16), count: 3)

    var body: some View {
        VStack(spacing: 0) {
            dragHandle
            headerRow
            Divider()
            iconGrid
        }
        .background(Color.white)
        .presentationDetents([.large])
        .presentationDragIndicator(.hidden)
    }

    // MARK: - Sub Views

    private var dragHandle: some View {
        Capsule()
            .fill(Color(UIColor.systemGray4))
            .frame(width: 36, height: 4)
            .padding(.top, 12)
            .padding(.bottom, 4)
    }

    private var headerRow: some View {
        ZStack {
            Text("App Icon")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.primary)

            HStack {
                Spacer()
                Button {
                    dismiss()
                } label: {
                    ZStack {
                        Circle()
                            .fill(Color(UIColor.systemGray5))
                            .frame(width: 30, height: 30)
                        Image(systemName: "xmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(Color(UIColor.systemGray))
                    }
                }
                .buttonStyle(.plain)
                .padding(.trailing, 20)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
    }

    private var iconGrid: some View {
        ScrollView(showsIndicators: false) {
            LazyVGrid(columns: columns, spacing: 20) {
                ForEach(icons) { icon in
                    iconCell(icon)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 24)
            .padding(.bottom, 48)
        }
    }

    private func iconCell(_ icon: AppIconOption) -> some View {
        let isActive: Bool = {
            if icon.isDefault { return currentIcon == nil }
            return currentIcon == icon.id
        }()

        return Button {
            selectIcon(icon)
        } label: {
            VStack(spacing: 10) {
                ZStack {
                    // Background icon square
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(icon.bgColor)
                        .frame(width: 92, height: 92)

                    // SF Symbol overlay
                    Image(systemName: icon.systemSymbol)
                        .font(.system(size: 38, weight: .medium))
                        .foregroundColor(.white.opacity(0.95))
                        .shadow(color: .black.opacity(0.15), radius: 4, y: 2)
                }
                // Outer border only for active — no checkmark
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(isActive ? Color.primary : Color.clear, lineWidth: 3)
                        .padding(-4)
                )
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .padding(4) // Space for the outer border

                Text(icon.displayName)
                    .font(.system(size: 12, weight: isActive ? .semibold : .regular))
                    .foregroundColor(isActive ? .primary : Color(UIColor.systemGray))
            }
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.3, dampingFraction: 0.75), value: isActive)
    }

    // MARK: - Helpers

    private func selectIcon(_ icon: AppIconOption) {
        let iconName: String? = icon.isDefault ? nil : icon.id
        UIApplication.shared.setAlternateIconName(iconName) { error in
            if error == nil {
                withAnimation { currentIcon = iconName }
            }
        }
    }
}

#Preview {
    AppIconPickerSheet()
}
