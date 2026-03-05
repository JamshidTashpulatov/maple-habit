import SwiftUI
import UniformTypeIdentifiers

struct SettingsView: View {
    @Binding var isPresented: Bool
    var onReset: (() -> Void)? = nil
    var onExport: (() -> Data?)? = nil
    var onImport: ((Data) -> Void)? = nil
    
    @State private var globalNotifications: Bool = true
    @State private var showResetConfirmation: Bool = false
    @State private var showTransferData: Bool = false
    
    enum TransferDataTab {
        case importData, backupProgress
    }
    @State private var selectedTransferTab: TransferDataTab = .importData
    
    // File Transfer State
    @State private var showExporter: Bool = false
    @State private var showImporter: Bool = false
    @State private var exportDoc: HabitTransferDocument?
    
    // Reminder Time State
    @State private var defaultReminderTime: String = "30 Mins"
    
    // Feedback State
    @State private var showFeedbackModal: Bool = false
    @State private var feedbackText: String = ""
    
    // Rate App State
    @State private var showRateAppModal: Bool = false
    @State private var rating: Int = 0
    
    var body: some View {
        VStack(spacing: 0) {
            // Drag indicator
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
                    
                    // Transfer data PRO
                    SettingsRowButton(
                        icon: "settings-cloud",
                        title: "Transfer data",
                        showPro: true
                    ) {
                        withAnimation {
                            showTransferData = true
                        }
                    }
                    
                    // Reset all progress
                    SettingsRowButton(
                        icon: "settings-progress",
                        title: "Reset all progress"
                    ) {
                        withAnimation {
                            showResetConfirmation = true
                        }
                    }
                    
                    // Global notifications (Toggle)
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
                    
                    // Default reminder time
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
                    
                    // What's included in Pro?
                    SettingsRowButton(
                        icon: "settings-stars",
                        title: "What's included in Pro?"
                    ) {
                        // Action
                    }
                    
                    // Send feedback
                    SettingsRowButton(
                        icon: "settings-chat",
                        title: "Send feedback"
                    ) {
                        withAnimation {
                            showFeedbackModal = true
                        }
                    }
                    
                    // Report a bug
                    SettingsRowButton(
                        icon: "settings-promotion",
                        title: "Report a bug"
                    ) {
                        // Action
                    }
                    
                    // Rate the app
                    SettingsRowButton(
                        icon: "settings-star",
                        title: "Rate the app"
                    ) {
                        withAnimation {
                            showRateAppModal = true
                        }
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
                        FullWidthButton(title: "Reset anyway", style: .destructive, height: 50, cornerRadius: 30) {
                            onReset?()
                            withAnimation { showResetConfirmation = false }
                        }
                        
                        FullWidthButton(title: "Cancel", style: .secondary, height: 59, cornerRadius: 30) {
                            withAnimation { showResetConfirmation = false }
                        }
                    }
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
                        
                        // Icon Placeholder
                        Image(selectedTransferTab == .importData ? "settings-import" : "settings-export") 
                            .resizable()
                            .scaledToFit()
                            .frame(width: 160, height: 220)
                            .padding(.bottom, 24)
                        
                        // Title
                        Text(selectedTransferTab == .importData ? "Import Data" : "Back up your progress")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.black)
                            .padding(.bottom, 8)
                        
                        // Description
                        Text(selectedTransferTab == .importData ? "Import your previous data and pick up\nwhere you left off." : "Download your habit data\nanytime as a file, just in case.")
                            .font(.system(size: 16, weight: .regular))
                            .foregroundColor(Color(UIColor.systemGray))
                            .multilineTextAlignment(.center)
                            .padding(.bottom, 40)
                        
                    // Action Button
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
                    case .success(_):
                        print("Saved to \\(url)")
                        withAnimation { showTransferData = false }
                    case .failure(_):
                        print("Export error: \\(error.localizedDescription)")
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
                            print("Import read error: \\(error.localizedDescription)")
                        }
                        
                    case .failure(let error):
                        print("Import error: \\(error.localizedDescription)")
                    }
                }
            }
            
            if showFeedbackModal {
                OverlaySheet(isPresented: $showFeedbackModal, alignment: .center, horizontalPadding: 24) {
                    VStack(alignment: .leading, spacing: 0) {
                        HStack(alignment: .top) {
                            ZStack(alignment: .topLeading) {
                                if feedbackText.isEmpty {
                                    Text("Type feedback")
                                        .font(.system(size: 20, weight: .bold))
                                        .foregroundColor(Color.black.opacity(0.3))
                                        .padding(.top, 8)
                                        .padding(.leading, 4)
                                }
                                TextEditor(text: $feedbackText)
                                    .frame(height: 120)
                                    .scrollContentBackground(.hidden)
                                    .background(Color.clear)
                                    .tint(Color.toggleGreenColor)
                            }
                            
                            Button {
                                withAnimation {
                                    showFeedbackModal = false
                                    feedbackText = ""
                                }
                            } label: {
                                Image("xmark")
                                    .renderingMode(.template)
                                    .foregroundColor(.grayiconColor)
                                    .frame(width: 33, height: 33)
                                    .background(Color.black.opacity(0.05))
                                    .clipShape(Circle())
                            }
                        }
                        
                        HStack {
                            Spacer()
                            Button {
                                withAnimation {
                                    showFeedbackModal = false
                                    feedbackText = ""
                                }
                            } label: {
                                Text("Submit")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 18)
                                    .padding(.vertical, 10)
                                    .background(Color.black)
                                    .clipShape(Capsule())
                            }
                        }
                        .padding(.top, 16)
                    }
                    .padding(24)
                }
                .zIndex(202)
            }
            
            if showRateAppModal {
                OverlaySheet(isPresented: $showRateAppModal, cornerRadius: 40) {
                    // Stars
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
                            .background(Color.tintGreenColor) // Green PRO badge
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
