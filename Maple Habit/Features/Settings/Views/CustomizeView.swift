import SwiftUI

// MARK: - App Icon Model

struct AppIconOption: Identifiable {
    let id: String
    let displayName: String
    let previewImageName: String   // imageset name for UI preview
    let alternateIconName: String? // nil = primary/default icon
    let fallbackColors: [Color]    // Used when asset not found
}

// MARK: - App Icon Picker Sheet

struct AppIconPickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var currentIcon: String? = UIApplication.shared.alternateIconName

    private let icons: [AppIconOption] = [
        AppIconOption(
            id: "default", displayName: "Default",
            previewImageName: "AppIconPreview-Default",
            alternateIconName: nil,
            fallbackColors: [Color(red: 0.72, green: 0.92, blue: 0.20), Color(red: 0.55, green: 0.85, blue: 0.12)]
        ),
        AppIconOption(
            id: "dark", displayName: "Dark",
            previewImageName: "AppIconPreview-Dark",
            alternateIconName: "AppIcon-Dark",
            fallbackColors: [Color(red: 0.12, green: 0.12, blue: 0.14), Color(red: 0.22, green: 0.22, blue: 0.25)]
        ),
        AppIconOption(
            id: "sunset", displayName: "Sunset",
            previewImageName: "AppIconPreview-Sunset",
            alternateIconName: "AppIcon-Sunset",
            fallbackColors: [Color(red: 0.95, green: 0.55, blue: 0.05), Color(red: 0.85, green: 0.32, blue: 0.05)]
        ),
        AppIconOption(
            id: "aurora", displayName: "Aurora",
            previewImageName: "AppIconPreview-Aurora",
            alternateIconName: "AppIcon-Aurora",
            fallbackColors: [Color(red: 0.62, green: 0.82, blue: 0.92), Color(red: 0.72, green: 0.72, blue: 0.95)]
        ),
        AppIconOption(
            id: "lavender", displayName: "Lavender",
            previewImageName: "AppIconPreview-Lavender",
            alternateIconName: "AppIcon-Lavender",
            fallbackColors: [Color(red: 0.75, green: 0.62, blue: 0.92), Color(red: 0.92, green: 0.72, blue: 0.72)]
        ),
        AppIconOption(
            id: "ocean", displayName: "Ocean",
            previewImageName: "AppIconPreview-Ocean",
            alternateIconName: "AppIcon-Ocean",
            fallbackColors: [Color(red: 0.30, green: 0.55, blue: 0.80), Color(red: 0.82, green: 0.72, blue: 0.52)]
        ),
    ]

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 14), count: 3)

    var body: some View {
        VStack(spacing: 0) {
            dragHandle
            headerRow
            iconGrid
        }
        .background(Color(UIColor.systemBackground))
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
                Button { dismiss() } label: {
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
            .padding(.top, 20)
            .padding(.bottom, 48)
        }
    }

    private func iconCell(_ icon: AppIconOption) -> some View {
        let isActive: Bool = {
            if icon.alternateIconName == nil { return currentIcon == nil }
            return currentIcon == icon.alternateIconName
        }()

        return Button {
            selectIcon(icon)
        } label: {
            VStack(spacing: 9) {
                iconThumbnail(icon: icon, isActive: isActive)

                Text(icon.displayName)
                    .font(.system(size: 12, weight: isActive ? .semibold : .regular))
                    .foregroundColor(isActive ? .primary : Color(UIColor.systemGray))
                    .lineLimit(1)
            }
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.3, dampingFraction: 0.75), value: isActive)
    }

    @ViewBuilder
    private func iconThumbnail(icon: AppIconOption, isActive: Bool) -> some View {
        let size: CGFloat = 90
        let radius: CGFloat = 22
        let gap: CGFloat = 4
        let borderWidth: CGFloat = 2.5

        ZStack {
            if isActive {
                RoundedRectangle(cornerRadius: radius + gap + borderWidth / 2, style: .continuous)
                    .stroke(Color(UIColor.systemGray3), lineWidth: borderWidth)
                    .frame(width: size + (gap + borderWidth) * 2, height: size + (gap + borderWidth) * 2)
            }
            iconPreviewImage(icon: icon, size: size, radius: radius)
        }
        .frame(width: size + (gap + borderWidth) * 2 + 2, height: size + (gap + borderWidth) * 2 + 2)
    }

    @ViewBuilder
    private func iconPreviewImage(icon: AppIconOption, size: CGFloat, radius: CGFloat) -> some View {
        let loaded = Self.loadPreviewImage(icon)
        if let img = loaded {
            Image(uiImage: img)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: size, height: size)
                .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
        } else {
            ZStack {
                LinearGradient(
                    colors: icon.fallbackColors,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                Image(systemName: "leaf.fill")
                    .font(.system(size: 32, weight: .medium))
                    .foregroundColor(.white.opacity(0.88))
                    .shadow(color: .black.opacity(0.12), radius: 4, y: 2)
            }
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
        }
    }

    private static func loadPreviewImage(_ icon: AppIconOption) -> UIImage? {
        // Try imageset name first
        if let img = UIImage(named: icon.previewImageName) { return img }
        // Try bundle resource file
        let nameNoExt = (icon.previewImageName as NSString).deletingPathExtension
        let ext = (icon.previewImageName as NSString).pathExtension
        if !ext.isEmpty, let path = Bundle.main.path(forResource: nameNoExt, ofType: ext),
           let img = UIImage(contentsOfFile: path) { return img }
        // Try the mapped jpg files directly in the bundle
        let jpgMap: [String: String] = [
            "AppIconPreview-Default": "app_icon_01",
            "AppIconPreview-Dark": "app_icon_02",
            "AppIconPreview-Sunset": "app_icon_03",
            "AppIconPreview-Aurora": "app_icon_04",
            "AppIconPreview-Lavender": "app_icon_05",
            "AppIconPreview-Ocean": "app_icon_06"
        ]
        if let baseName = jpgMap[icon.previewImageName],
           let path = Bundle.main.path(forResource: baseName, ofType: "jpg"),
           let img = UIImage(contentsOfFile: path) { return img }
        return nil
    }

    // MARK: - Icon Selection

    private func selectIcon(_ icon: AppIconOption) {
        UIApplication.shared.setAlternateIconName(icon.alternateIconName) { error in
            DispatchQueue.main.async {
                if error == nil {
                    withAnimation { currentIcon = icon.alternateIconName }
                }
            }
        }
    }
}

#Preview {
    AppIconPickerSheet()
}
