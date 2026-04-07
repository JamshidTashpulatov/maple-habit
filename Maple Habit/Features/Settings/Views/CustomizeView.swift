import SwiftUI

struct CustomizeView: View {
    @ObservedObject private var store = CustomizationStore.shared
    @Environment(\.dismiss) private var dismiss
    @State private var showIconPicker = false

    private let colorColumns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 3)
    private let bgColumns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 3)

    var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 28) {
                    heroBGSection
                    Divider().padding(.horizontal, 4)
                    accentColorSection
                    Divider().padding(.horizontal, 4)
                    appIconSection
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 40)
            }
            .background(Color(UIColor.systemGroupedBackground))
            .navigationTitle("Customize")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(.system(size: 16, weight: .semibold))
                }
            }
        }
        .sheet(isPresented: $showIconPicker) {
            AppIconPickerSheet()
        }
    }

    // MARK: - Hero BG

    private var heroBGSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader(icon: "photo.fill", title: "Hero Background")
            LazyVGrid(columns: bgColumns, spacing: 12) {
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
                ZStack(alignment: .bottomTrailing) {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(style.gradient)
                        .frame(height: 64)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(isSelected ? Color.white : Color.clear, lineWidth: 3)
                        )
                        .shadow(color: isSelected ? style.previewColors[0].opacity(0.5) : .clear, radius: 8, y: 4)

                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                            .padding(6)
                    }
                }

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
            sectionHeader(icon: "paintpalette.fill", title: "Primary Color")
            LazyVGrid(columns: colorColumns, spacing: 12) {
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
                ZStack {
                    Circle()
                        .fill(accent.color)
                        .frame(width: 52, height: 52)
                        .overlay(
                            Circle()
                                .strokeBorder(isSelected ? accent.color.opacity(0.4) : Color.clear, lineWidth: 4)
                                .scaleEffect(1.28)
                        )
                    if isSelected {
                        Image(systemName: "checkmark")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(.white)
                    }
                }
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
            sectionHeader(icon: "app.badge.fill", title: "App Icon")

            Button {
                showIconPicker = true
            } label: {
                HStack(spacing: 14) {
                    appIconPreviewBox
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Change App Icon")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.primary)
                        Text("Default, Dark, Color variants")
                            .font(.system(size: 13))
                            .foregroundColor(Color(UIColor.systemGray))
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color(UIColor.systemGray3))
                }
                .padding(16)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .buttonStyle(.plain)
        }
    }

    private var appIconPreviewBox: some View {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
            .fill(Color(UIColor.systemGray5))
            .frame(width: 48, height: 48)
            .overlay(
                Image(systemName: "leaf.fill")
                    .font(.system(size: 22))
                    .foregroundColor(Color(red: 0.20, green: 0.78, blue: 0.35))
            )
    }

    // MARK: - Section Header

    private func sectionHeader(icon: String, title: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Color(red: 0.20, green: 0.78, blue: 0.35))
            Text(title)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(.primary)
        }
    }
}

// MARK: - App Icon Picker Sheet

struct AppIconPickerSheet: View {
    @Environment(\.dismiss) private var dismiss

    private let icons: [(name: String?, label: String, bg: Color)] = [
        (nil,              "Default", Color(red: 0.20, green: 0.78, blue: 0.35)),
        ("AppIcon-Dark",   "Dark",    Color.black),
        ("AppIcon-Color",  "Color",   Color(red: 0.40, green: 0.20, blue: 0.90)),
    ]

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 20), count: 3)

    var body: some View {
        VStack(spacing: 0) {
            DragIndicator().padding(.top, 16)

            HStack {
                Spacer()
                Text("App Icon")
                    .font(.system(size: 18, weight: .bold))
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
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 24)

            LazyVGrid(columns: columns, spacing: 28) {
                ForEach(icons, id: \.label) { icon in
                    iconCell(icon)
                }
            }
            .padding(.horizontal, 24)

            Spacer()
        }
        .background(Color.white)
        .presentationDetents([.medium])
    }

    private func iconCell(_ icon: (name: String?, label: String, bg: Color)) -> some View {
        let isCurrent: Bool = {
            let current = UIApplication.shared.alternateIconName
            if icon.name == nil { return current == nil }
            return current == icon.name
        }()

        return VStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(icon.bg)
                    .frame(width: 80, height: 80)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .strokeBorder(Color(UIColor.systemGray4), lineWidth: 1)
                    )

                Image(systemName: "leaf.fill")
                    .font(.system(size: 34))
                    .foregroundColor(.white)
            }
            .shadow(color: .black.opacity(0.08), radius: 6, y: 3)

            ZStack {
                Circle()
                    .fill(isCurrent ? Color.black : Color(UIColor.systemGray5))
                    .frame(width: 22, height: 22)
                if isCurrent {
                    Image(systemName: "checkmark")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.white)
                }
            }
        }
        .onTapGesture {
            UIApplication.shared.setAlternateIconName(icon.name) { _ in }
        }
    }
}

#Preview {
    CustomizeView()
}
