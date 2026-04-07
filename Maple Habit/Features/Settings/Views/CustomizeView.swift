import SwiftUI

struct CustomizeView: View {
    @ObservedObject private var store = CustomizationStore.shared
    @Environment(\.dismiss) private var dismiss

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 3)

    var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 32) {
                    heroBGSection
                    accentColorSection
                    appIconSection
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 40)
            }
            .navigationTitle("Customize")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(.system(size: 16, weight: .semibold))
                }
            }
        }
    }

    // MARK: - Hero BG

    private var heroBGSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader(icon: "photo", title: "Hero Background")

            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(HeroBGStyle.allCases) { style in
                    heroBGCell(style)
                }
            }
        }
    }

    private func heroBGCell(_ style: HeroBGStyle) -> some View {
        let isSelected = store.heroBGStyle == style
        return Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                store.heroBGStyle = style
            }
        } label: {
            VStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(style.gradient)
                    .frame(height: 64)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(isSelected ? Color.white : Color.clear, lineWidth: 3)
                    )
                    .shadow(color: isSelected ? style.previewColors[0].opacity(0.5) : .clear, radius: 8, y: 4)

                Text(style.label)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(isSelected ? .primary : Color(UIColor.systemGray2))
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Accent Color

    private var accentColorSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader(icon: "paintpalette", title: "Primary Color")

            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(PrimaryAccentColor.allCases) { accent in
                    accentColorCell(accent)
                }
            }
        }
    }

    private func accentColorCell(_ accent: PrimaryAccentColor) -> some View {
        let isSelected = store.primaryAccentColor == accent
        return Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                store.primaryAccentColor = accent
            }
        } label: {
            VStack(spacing: 8) {
                Circle()
                    .fill(accent.color)
                    .frame(width: 52, height: 52)
                    .overlay(
                        Circle()
                            .strokeBorder(isSelected ? accent.color.opacity(0.6) : Color.clear, lineWidth: 4)
                            .scaleEffect(1.25)
                    )
                    .overlay(
                        isSelected
                            ? Image(systemName: "checkmark")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundStyle(.white)
                            : nil
                    )

                Text(accent.label)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(isSelected ? .primary : Color(UIColor.systemGray2))
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }

    // MARK: - App Icon

    private var appIconSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader(icon: "app.badge", title: "App Icon")

            appIconGrid
        }
    }

    private var appIconGrid: some View {
        let icons: [(name: String?, label: String)] = [
            (nil, "Default"),
            ("AppIcon-Dark", "Dark"),
            ("AppIcon-Color", "Color"),
        ]
        return HStack(spacing: 16) {
            ForEach(icons, id: \.label) { icon in
                appIconCell(alternateIconName: icon.name, label: icon.label)
            }
            Spacer()
        }
    }

    private func appIconCell(alternateIconName: String?, label: String) -> some View {
        let isCurrent: Bool = {
            let currentIcon = UIApplication.shared.alternateIconName
            if alternateIconName == nil { return currentIcon == nil }
            return currentIcon == alternateIconName
        }()

        return Button {
            UIApplication.shared.setAlternateIconName(alternateIconName) { _ in }
        } label: {
            VStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color(UIColor.systemGray5))
                    .frame(width: 64, height: 64)
                    .overlay(
                        Image(systemName: "app.fill")
                            .font(.system(size: 32))
                            .foregroundStyle(Color(UIColor.systemGray2))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(isCurrent ? Color.accentColor : Color.clear, lineWidth: 3)
                    )

                Text(label)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(isCurrent ? .primary : Color(UIColor.systemGray2))
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Section Header

    private func sectionHeader(icon: String, title: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Color.accentColor)
            Text(title)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(.primary)
        }
    }
}

#Preview {
    CustomizeView()
}
