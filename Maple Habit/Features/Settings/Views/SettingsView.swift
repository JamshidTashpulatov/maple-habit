import SwiftUI
import UniformTypeIdentifiers

struct SettingsView: View {
    @Binding var isPresented: Bool
    var isSubscribed: Bool = false
    var onReset: (() -> Void)? = nil
    var onExport: (() -> Data?)? = nil
    var onImport: ((Data) -> Void)? = nil

    @State private var globalNotifications: Bool = true
    @State private var showResetConfirmation: Bool = false
    @State private var showTransferData: Bool = false
    @State private var showIconPicker: Bool = false
    @State private var showPaywall: Bool = false
    @AppStorage("userFullName") private var userFullName: String = ""

    enum TransferDataTab { case importData, backupProgress }
    @State private var selectedTransferTab: TransferDataTab = .importData
    @State private var showExporter: Bool = false
    @State private var showImporter: Bool = false
    @State private var exportDoc: HabitTransferDocument?

    var body: some View {
        VStack(spacing: 0) {
            DragIndicator()
                .padding(.top, 12)
                .padding(.bottom, 10)

            sheetHeader
                .padding(.horizontal, 20)
                .padding(.bottom, 18)

            ZStack(alignment: .top) {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        personalizationSection
                        dataSection
                        supportSection
                        legalSection
                    }
                    .padding(.top, 8)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 40)
                }

                LinearGradient(
                    stops: [
                        .init(color: Color(UIColor.systemGroupedBackground), location: 0.0),
                        .init(color: Color(UIColor.systemGroupedBackground).opacity(0), location: 1.0)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 20)
                .allowsHitTesting(false)
            }
        }
        .background(Color(UIColor.systemGroupedBackground))
        .overlay { overlayContent }
        .sheet(isPresented: $showPaywall) { PaywallView() }
        .sheet(isPresented: $showIconPicker) { AppIconPickerSheet() }
    }

    private var sheetHeader: some View {
        ZStack {
            Text("Settings")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.black)

            HStack {
                Button {
                    isPresented = false
                } label: {
                    Circle()
                        .fill(Color(UIColor.systemGray6))
                        .frame(width: 44, height: 44)
                        .overlay(
                            Image(systemName: "xmark")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundStyle(Color.black.opacity(0.85))
                        )
                }
                .buttonStyle(.plain)

                Spacer()

                Button {
                    isPresented = false
                } label: {
                    Circle()
                        .fill(Color.tintGreenColor)
                        .frame(width: 44, height: 44)
                        .shadow(color: Color.black.opacity(0.10), radius: 10, y: 6)
                        .overlay(
                            Image(systemName: "checkmark")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundStyle(.white)
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Personalization Section

    private var personalizationSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            sectionLabel("Personalization")
            SettingsCard {
                SettingsInlineTextFieldRow(
                    iconName: "person.fill",
                    iconBgColor: Color(UIColor.systemGray4),
                    title: "Name",
                    placeholder: "Your name",
                    text: $userFullName
                )

                Divider().padding(.leading, 64)

                SettingsCardRow(
                    iconName: "app.badge.fill",
                    iconBgColor: Color(red: 0.40, green: 0.20, blue: 0.90),
                    title: "Change App Icon",
                    subtitle: nil,
                    trailingType: .chevron
                ) { showIconPicker = true }
            }
        }
    }

    // MARK: - Customize Section

    private var customizeSection: some View {
        EmptyView()
    }

    // MARK: - Data Section

    private var dataSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            sectionLabel("Data & Account")
            SettingsCard {
                SettingsCardRow(
                    iconName: "icloud.fill",
                    iconBgColor: Color(red: 0.20, green: 0.60, blue: 0.95),
                    title: "Transfer data",
                    subtitle: nil,
                    trailingType: .pro
                ) {
                    if !UserDefaultsStore.isSubscribed { showPaywall = true }
                    else { withAnimation { showTransferData = true } }
                }

                Divider().padding(.leading, 64)

                SettingsCardRow(
                    iconName: "bell.fill",
                    iconBgColor: Color(red: 0.95, green: 0.45, blue: 0.10),
                    title: "Global notifications",
                    subtitle: nil,
                    trailingType: .toggle($globalNotifications)
                ) {}

                Divider().padding(.leading, 64)

                SettingsCardRow(
                    iconName: "arrow.clockwise.circle.fill",
                    iconBgColor: Color(red: 0.95, green: 0.25, blue: 0.25),
                    title: "Reset all progress",
                    subtitle: nil,
                    trailingType: .chevron
                ) { withAnimation { showResetConfirmation = true } }
            }
        }
    }

    // MARK: - Support Section

    private var supportSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            sectionLabel("Support")
            SettingsCard {
                if !isSubscribed {
                    SettingsCardRow(
                        iconName: "star.fill",
                        iconBgColor: Color(red: 0.95, green: 0.70, blue: 0.10),
                        title: "What's included in Pro?",
                        subtitle: nil,
                        trailingType: .chevron
                    ) { showPaywall = true }
                    Divider().padding(.leading, 64)
                }

                SettingsCardRow(
                    iconName: "bubble.left.fill",
                    iconBgColor: Color(red: 0.20, green: 0.78, blue: 0.45),
                    title: "Send feedback",
                    subtitle: nil,
                    trailingType: .chevron
                ) { mailTo(AppConstants.contactMail) }

                Divider().padding(.leading, 64)

                SettingsCardRow(
                    iconName: "ladybug.fill",
                    iconBgColor: Color(red: 0.95, green: 0.35, blue: 0.35),
                    title: "Report a bug",
                    subtitle: nil,
                    trailingType: .chevron
                ) { mailTo(AppConstants.contactMail) }

                Divider().padding(.leading, 64)

                SettingsCardRow(
                    iconName: "hand.thumbsup.fill",
                    iconBgColor: Color(red: 0.95, green: 0.60, blue: 0.10),
                    title: "Rate the app",
                    subtitle: nil,
                    trailingType: .chevron
                ) { rateApp() }
            }
        }
    }

    // MARK: - Legal Section

    private var legalSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            sectionLabel("Legal")
            SettingsCard {
                SettingsCardRow(
                    iconName: "lock.shield.fill",
                    iconBgColor: Color(red: 0.35, green: 0.35, blue: 0.90),
                    title: "Privacy Policy",
                    subtitle: nil,
                    trailingType: .chevron
                ) { openUrl(AppConstants.ppURL) }

                Divider().padding(.leading, 64)

                SettingsCardRow(
                    iconName: "doc.text.fill",
                    iconBgColor: Color(red: 0.40, green: 0.40, blue: 0.45),
                    title: "Terms of Use",
                    subtitle: nil,
                    trailingType: .chevron
                ) { openUrl(AppConstants.touURL) }
            }
        }
    }

    // MARK: - Overlay Content

    @ViewBuilder
    private var overlayContent: some View {
        if showResetConfirmation {
            OverlaySheet(isPresented: $showResetConfirmation, horizontalPadding: 22) {
                Image("settings-claps").padding(.vertical, 16)
                Text("Reset all progress?")
                    .font(.system(size: 24, weight: .semibold)).foregroundColor(.black).padding(.bottom, 8)
                Text("This will erase all your habits, history,\nand garden progress.\nThis action cannot be undone.")
                    .font(.system(size: 16, weight: .medium)).foregroundColor(Color(UIColor.systemGray))
                    .multilineTextAlignment(.center).padding(.bottom, 32)
                HStack(spacing: 8) {
                    FullWidthButton(title: "Reset anyway", style: .destructive, height: 59, cornerRadius: 30) {
                        onReset?(); withAnimation { showResetConfirmation = false }
                    }
                    FullWidthButton(title: "Cancel", style: .secondary, height: 59, cornerRadius: 30) {
                        withAnimation { showResetConfirmation = false }
                    }
                }
                .padding(.bottom, 20).padding(.horizontal, 24)
            }
            .zIndex(200)
        }

        if showTransferData {
            transferDataOverlay.zIndex(201)
        }
    }

    private var transferDataOverlay: some View {
        OverlaySheet(isPresented: $showTransferData, horizontalPadding: 22) {
            SegmentedPicker(
                options: [TransferDataTab.importData, .backupProgress],
                selected: $selectedTransferTab,
                label: { $0 == .importData ? "Import data" : "Back up progress" }
            )
            .padding(.top, 24).padding(.horizontal, 24).padding(.bottom, 32)

            Image(selectedTransferTab == .importData ? "settings-import" : "settings-export")
                .resizable().scaledToFit().frame(width: 160, height: 220).padding(.bottom, 24)

            Text(selectedTransferTab == .importData ? "Import Data" : "Back up your progress")
                .font(.system(size: 20, weight: .bold)).foregroundColor(.black).padding(.bottom, 8)

            Text(selectedTransferTab == .importData ? "Import your previous data and pick up\nwhere you left off." : "Download your habit data\nanytime as a file, just in case.")
                .font(.system(size: 16)).foregroundColor(Color(UIColor.systemGray))
                .multilineTextAlignment(.center).padding(.bottom, 40)

            FullWidthButton(
                title: selectedTransferTab == .importData ? "Choose file" : "Export",
                style: .secondary, height: 59, cornerRadius: 30
            ) {
                if selectedTransferTab == .importData { showImporter = true }
                else if let data = onExport?() { exportDoc = HabitTransferDocument(data: data); showExporter = true }
            }
            .padding(.bottom, 30).padding(.horizontal, 24)
        }
        .ignoresSafeArea(edges: .bottom)
        .fileExporter(isPresented: $showExporter, document: exportDoc, contentType: .json, defaultFilename: "MapleHabitsBackup.json") { result in
            if case .success = result { withAnimation { showTransferData = false } }
        }
        .fileImporter(isPresented: $showImporter, allowedContentTypes: [.json], allowsMultipleSelection: false) { result in
            if case .success(let urls) = result, let url = urls.first,
               url.startAccessingSecurityScopedResource() {
                defer { url.stopAccessingSecurityScopedResource() }
                if let data = try? Data(contentsOf: url) {
                    onImport?(data); withAnimation { showTransferData = false }
                }
            }
        }
    }

    // MARK: - Helpers

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 13, weight: .semibold))
            .foregroundColor(Color(UIColor.systemGray))
            .padding(.horizontal, 4)
    }

    private func makeInitials(_ name: String) -> String {
        let parts = name.trimmingCharacters(in: .whitespaces).components(separatedBy: " ")
        let initials = parts.prefix(2).compactMap { $0.first.map { String($0) } }
        return initials.joined().uppercased()
    }
}

// MARK: - Card Container

struct SettingsCard<Content: View>: View {
    @ViewBuilder let content: Content
    var body: some View {
        VStack(spacing: 0) { content }
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

// MARK: - Row trailing type

enum SettingsRowTrailing {
    case chevron
    case pro
    case toggle(Binding<Bool>)
    case none
}

// MARK: - Card Row

struct SettingsCardRow: View {
    let iconName: String
    let iconBgColor: Color
    let title: String
    let subtitle: String?
    let trailingType: SettingsRowTrailing
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(iconBgColor)
                        .frame(width: 36, height: 36)
                    Image(systemName: iconName)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                    if let sub = subtitle {
                        Text(sub)
                            .font(.system(size: 12, weight: .regular))
                            .foregroundColor(Color(UIColor.systemGray))
                    }
                }

                Spacer()

                trailingView
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var trailingView: some View {
        switch trailingType {
        case .chevron:
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(Color(UIColor.systemGray3))
        case .pro:
            HStack(spacing: 6) {
                Text("PRO")
                    .font(.system(size: 11, weight: .bold)).foregroundColor(.white)
                    .padding(.horizontal, 7).padding(.vertical, 3)
                    .background(Color(red: 0.20, green: 0.78, blue: 0.35))
                    .clipShape(Capsule())
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color(UIColor.systemGray3))
            }
        case .toggle(let binding):
            Toggle("", isOn: binding)
                .labelsHidden()
                .tint(Color(red: 0.20, green: 0.78, blue: 0.35))
        case .none:
            EmptyView()
        }
    }
}

// MARK: - Inline text field row

struct SettingsInlineTextFieldRow: View {
    let iconName: String
    let iconBgColor: Color
    let title: String
    let placeholder: String
    @Binding var text: String

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(iconBgColor)
                    .frame(width: 36, height: 36)
                Image(systemName: iconName)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
            }

            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.primary)

            Spacer()

            TextField(placeholder, text: $text)
                .font(.system(size: 15, weight: .semibold))
                .multilineTextAlignment(.trailing)
                .textInputAutocapitalization(.words)
                .disableAutocorrection(true)
                .foregroundColor(.black)
                .padding(.horizontal, 12)
                .frame(width: 170, height: 36)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

// MARK: - Legacy SettingsRowButton (kept for compatibility)

struct SettingsRowButton: View {
    let icon: String
    let title: String
    var showPro: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(icon)
                Text(title)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.primary)
                if showPro {
                    Text("PRO")
                        .font(.system(size: 11, weight: .bold)).foregroundColor(.white)
                        .padding(.horizontal, 6).padding(.vertical, 2)
                        .background(Color(red: 0.20, green: 0.78, blue: 0.35)).clipShape(Capsule())
                }
                Spacer()
            }
            .padding(.vertical, 16).padding(.horizontal, 24).contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    ZStack {
        Color.gray.ignoresSafeArea()
        VStack { Spacer(); SettingsView(isPresented: .constant(true)) }
    }
}
