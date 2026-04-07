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
    @State private var showCustomize: Bool = false

    enum TransferDataTab {
        case importData, backupProgress
    }
    @State private var selectedTransferTab: TransferDataTab = .importData

    @State private var showExporter: Bool = false
    @State private var showImporter: Bool = false
    @State private var exportDoc: HabitTransferDocument?

    @AppStorage("defaultReminderTime") private var defaultReminderTime: String = "30 Mins"



    @State private var showRateAppModal: Bool = false
    @State private var rating: Int = 0
    @State private var showPaywall: Bool = false

    var body: some View {
        VStack(spacing: 0) {

            DragIndicator()
                .padding(.top, 22)

            Text("Settings")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.black)
                .kerning(-0.08)
                .padding(.top, 24)
                .padding(.bottom, 40)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {

                    // MARK: Customize Section
                    sectionLabel("Customize")

                    SettingsRowButton(
                        icon: "settings-stars",
                        title: "Customize app"
                    ) {
                        showCustomize = true
                    }

                    Divider().padding(.horizontal, 24)

                    // MARK: Data Section
                    sectionLabel("Data & Account")

                    SettingsRowButton(
                        icon: "settings-cloud",
                        title: "Transfer data",
                        showPro: true
                    ) {
                        if !UserDefaultsStore.isSubscribed {
                            showPaywall = true
                        } else {
                            withAnimation {
                                showTransferData = true
                            }
                        }
                        
                    }

                    SettingsRowButton(
                        icon: "settings-progress",
                        title: "Reset all progress"
                    ) {
                        withAnimation {
                            showResetConfirmation = true
                        }
                    }

                    HStack(spacing: 16) {
                        Image("settings-notifications")

                        Text("Global notifications")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.black)

                        Spacer()

                        Toggle("", isOn: $globalNotifications)
                            .labelsHidden()
                            .tint(Color.toggleGreenColor)
                    }
                    .padding(.vertical, 16)
                    .padding(.horizontal, 24)

                    Menu {
                        let options = ["30 Mins", "10 Mins", "5 Mins", "1 Hour", "1 Day", "20 Mins"]
                        ForEach(options, id: \.self) { option in
                            Button(option) {
                                defaultReminderTime = option
                            }
                        }
                    } label: {
                        HStack(spacing: 16) {
                            Image("settings-timer")

                            HStack(spacing: 6) {
                                Text("Default reminder time")
                                    .font(.system(size: 20, weight: .semibold))
                                    .foregroundColor(.primary)
                                    .kerning(-0.43)
                            }

                            Spacer()
                        }
                        .padding(.vertical, 16)
                        .padding(.horizontal, 24)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(PlainButtonStyle())

                    if !isSubscribed {
                        SettingsRowButton(
                            icon: "settings-stars",
                            title: "What's included in Pro?"
                        ) {
                            showPaywall = true
                        }
                    }

                    SettingsRowButton(
                        icon: "settings-chat",
                        title: "Send feedback"
                    ) {
                        mailTo(AppConstants.contactMail)
                    }

                    SettingsRowButton(
                        icon: "settings-promotion",
                        title: "Report a bug"
                    ) {
                        mailTo(AppConstants.contactMail)
                    }

                    SettingsRowButton(
                        icon: "settings-star",
                        title: "Rate the app"
                    ) {
                        rateApp()
//                        withAnimation {
//                            showRateAppModal = true
//                        }
                    }
                    
                    SettingsRowButton(
                        icon: "privacy",
                        title: "Privacy and Policy"
                    ) {
                        openUrl(AppConstants.ppURL)
                    }
                    
                    SettingsRowButton(
                        icon: "terms",
                        title: "Terms of Use"
                    ) {
                        openUrl(AppConstants.touURL)
                    }
                }
                .padding(.bottom, 39)
            }
        }
        .background(Color.white)
        .overlay {
            if showResetConfirmation {
                OverlaySheet(isPresented: $showResetConfirmation, horizontalPadding: 22) {
                    Image("settings-claps")
                        .padding(.bottom, 16)
                        .padding(.top, 16)

                    Text("Reset all progress?")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(.black)
                        .padding(.bottom, 8)

                    Text("This will erase all your habits, history,\nand garden progress.\nThis action cannot be undone.")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color(UIColor.systemGray))
                        .multilineTextAlignment(.center)
                        .padding(.bottom, 32)

                    HStack(spacing: 8) {
                        FullWidthButton(title: "Reset anyway", style: .destructive, height: 59  , cornerRadius: 30) {
                            onReset?()
                            withAnimation { showResetConfirmation = false }
                        }

                        FullWidthButton(title: "Cancel", style: .secondary, height: 59, cornerRadius: 30) {
                            withAnimation { showResetConfirmation = false }
                        }
                    }
                    .padding(.bottom, 20)
                    .padding(.horizontal, 24)
                }
                .zIndex(200)
            }

            if showTransferData {
                OverlaySheet(isPresented: $showTransferData, horizontalPadding: 22) {
                    SegmentedPicker(
                        options: [TransferDataTab.importData, .backupProgress],
                        selected: $selectedTransferTab,
                        label: { $0 == .importData ? "Import data" : "Back up progress" }
                    )
                    .padding(.top, 24)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 32)

                        Image(selectedTransferTab == .importData ? "settings-import" : "settings-export") 
                            .resizable()
                            .scaledToFit()
                            .frame(width: 160, height: 220)
                            .padding(.bottom, 24)

                        Text(selectedTransferTab == .importData ? "Import Data" : "Back up your progress")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.black)
                            .padding(.bottom, 8)

                        Text(selectedTransferTab == .importData ? "Import your previous data and pick up\nwhere you left off." : "Download your habit data\nanytime as a file, just in case.")
                            .font(.system(size: 16, weight: .regular))
                            .foregroundColor(Color(UIColor.systemGray))
                            .multilineTextAlignment(.center)
                            .padding(.bottom, 40)

                    FullWidthButton(
                        title: selectedTransferTab == .importData ? "Choose file" : "Export",
                        style: .secondary,
                        height: 59,
                        cornerRadius: 30
                    ) {
                        if selectedTransferTab == .importData {
                            showImporter = true
                        } else {
                            if let data = onExport?() {
                                exportDoc = HabitTransferDocument(data: data)
                                showExporter = true
                            }
                        }
                    }
                    .padding(.bottom, 30)
                    .padding(.horizontal, 24)
                }
                .ignoresSafeArea(edges: .bottom)
                .zIndex(201)
                .fileExporter(
                    isPresented: $showExporter,
                    document: exportDoc,
                    contentType: .json,
                    defaultFilename: "MapleHabitsBackup.json"
                ) { result in
                    switch result {
                    case .success(let url):
                        print("Saved to \(url)")
                        withAnimation { showTransferData = false }
                    case .failure(let error):
                        print("Export error: \(error.localizedDescription)")
                    }
                }
                .fileImporter(
                    isPresented: $showImporter,
                    allowedContentTypes: [.json],
                    allowsMultipleSelection: false
                ) { result in
                    switch result {
                    case .success(let urls):
                        guard let url = urls.first else { return }
                        guard url.startAccessingSecurityScopedResource() else { return }
                        defer { url.stopAccessingSecurityScopedResource() }
                        do {
                            let data = try Data(contentsOf: url)
                            onImport?(data)
                            withAnimation { showTransferData = false }
                        } catch {
                            print("Import read error: \(error.localizedDescription)")
                        }

                    case .failure(let error):
                        print("Import error: \(error.localizedDescription)")
                    }
                }
            }

            if showRateAppModal {
                OverlaySheet(isPresented: $showRateAppModal, cornerRadius: 40) {

                    HStack(spacing: 12) {
                        ForEach(1...5, id: \.self) { index in
                            Image("rate-star")
                                .renderingMode(.template)
                                .foregroundColor(index <= rating ? Color.accentGreenColor : Color(UIColor.systemGray5))
                                .onTapGesture {
                                    rating = index
                                }
                        }
                    }
                    .padding(.top, 40)
                    .padding(.bottom, 32)

                    Text("Rate this app")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(.black)
                        .padding(.bottom, 8)

                    Text("Let us know if we are serving you good")
                        .font(.system(size: 16, weight: .regular))
                        .foregroundColor(Color.secondaryTextColor.opacity(0.6))
                        .padding(.bottom, 34)

                    FullWidthButton(title: "Submit") {
                        withAnimation {
                            showRateAppModal = false
                            rating = 0
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 24)
                }
                .zIndex(203)
            }
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
        .sheet(isPresented: $showCustomize) {
            CustomizeView()
        }
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 13, weight: .semibold))
            .foregroundColor(Color(UIColor.systemGray2))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.top, 20)
            .padding(.bottom, 4)
    }
}

// MARK: - Helper Settings Row
struct SettingsRowButton: View {
    let icon: String
    let title: String
    var showPro: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(icon)

                HStack(spacing: 6) {
                    Text(title)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.primary)
                        .kerning(-0.43)

                    if showPro {
                        Text("PRO")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.tintGreenColor) 
                            .clipShape(Capsule())
                    }
                }

                Spacer()
            }
            .padding(.vertical, 16)
            .padding(.horizontal, 24)
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    ZStack {
        Color.gray.ignoresSafeArea()
        VStack {
            Spacer()
            SettingsView(isPresented: .constant(true))
        }
    }
}
