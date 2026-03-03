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
            Capsule()
                .fill(Color.dragIndicatorColor)
                .frame(width: 40, height: 5)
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
                            .tint(Color(hex: "34C759"))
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
                ZStack(alignment: .bottom) {
                    Color.black.opacity(0.4)
                        .ignoresSafeArea()
                        .onTapGesture {
                            withAnimation { showResetConfirmation = false }
                        }
                    
                    VStack(spacing: 0) {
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
                            Button {
                                // Action: Reset all progress
                                onReset?()
                                withAnimation { showResetConfirmation = false }
                            } label: {
                                Text("Reset anyway")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 50)
                                    .background(Color(hex: "EF6B5A")) // Red color from screenshot
                                    .cornerRadius(30)
                            }
                            
                            Button {
                                withAnimation { showResetConfirmation = false }
                            } label: {
                                Text("Cancel")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.black)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 59)
                                    .background(Color(hex: "F4F4F4"))
                                    .cornerRadius(30)
                            }
                        }
                        .padding(.horizontal, 24)
                    }
                    .padding(.top, 40)
                    .padding(.bottom, 20)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
                    .padding(.horizontal, 22)
                    .padding(.bottom, 16)
                }
                .zIndex(200)
            }
            
            if showTransferData {
                ZStack(alignment: .bottom) {
                    Color.black.opacity(0.4)
                        .ignoresSafeArea()
                        .onTapGesture {
                            withAnimation { showTransferData = false }
                        }
                    
                    VStack(spacing: 0) {
                        // Custom Segmented Picker
                        HStack(spacing: 0) {
                            // Import Data segment
                            Button {
                                withAnimation { selectedTransferTab = .importData }
                            } label: {
                                Text("Import data")
                                    .font(.system(size: 14, weight: selectedTransferTab == .importData ? .semibold : .regular))
                                    .foregroundColor(selectedTransferTab == .importData ? .black : Color(UIColor.systemGray))
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 40)
                                    .background(selectedTransferTab == .importData ? Color.white : Color.clear)
                                    .cornerRadius(20)
                                    .shadow(color: selectedTransferTab == .importData ? .black.opacity(0.05) : .clear, radius: 2, x: 0, y: 1)
                            }
                            
                            // Back up progress segment 
                            Button {
                                withAnimation { selectedTransferTab = .backupProgress }
                            } label: {
                                Text("Back up progress")
                                    .font(.system(size: 14, weight: selectedTransferTab == .backupProgress ? .semibold : .regular))
                                    .foregroundColor(selectedTransferTab == .backupProgress ? .black : Color(UIColor.systemGray))
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 40)
                                    .background(selectedTransferTab == .backupProgress ? Color.white : Color.clear)
                                    .cornerRadius(20)
                                    .shadow(color: selectedTransferTab == .backupProgress ? .black.opacity(0.05) : .clear, radius: 2, x: 0, y: 1)
                            }
                        }
                        .padding(4)
                        .background(Color(hex: "F4F4F4"))
                        .cornerRadius(24)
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
                        Button {
                            if selectedTransferTab == .importData {
                                // Action: Open file picker
                                showImporter = true
                            } else {
                                // Action: Export
                                if let data = onExport?() {
                                    exportDoc = HabitTransferDocument(data: data)
                                    showExporter = true
                                }
                            }
                        } label: {
                            Text(selectedTransferTab == .importData ? "Choose file" : "Export")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .frame(height: 59)
                                .background(Color(hex: "F4F4F4")) // Light gray from screenshot
                                .cornerRadius(30)
                        }
                        .padding(.horizontal, 24)
                    }
                    .padding(.bottom, 16)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
                    .padding(.horizontal, 22)
                    .padding(.bottom, 16)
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
                ZStack {
                    Color.black.opacity(0.4)
                        .ignoresSafeArea()
                        .onTapGesture {
                            withAnimation {
                                showFeedbackModal = false
                                feedbackText = ""
                            }
                        }
                    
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
                                    .tint(Color(hex: "34C759"))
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
                                // Submit action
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
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
                    .padding(.horizontal, 24)
                }
                .zIndex(202)
            }
            
            if showRateAppModal {
                ZStack(alignment: .bottom) {
                    Color.black.opacity(0.4)
                        .ignoresSafeArea()
                        .onTapGesture {
                            withAnimation {
                                showRateAppModal = false
                                rating = 0
                            }
                        }
                        
                    
                    VStack(spacing: 0) {
                        // Stars
                        HStack(spacing: 12) {
                            ForEach(1...5, id: \.self) { index in
                                Image("rate-star")
                                    .renderingMode(.template)
                                    .foregroundColor(index <= rating ? Color(hex: "C3FD40") : Color(UIColor.systemGray5))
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
                        
                        Button {
                            // Submit action
                            withAnimation {
                                showRateAppModal = false
                                rating = 0
                            }
                        } label: {
                            Text("Submit")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(Color(hex: "F4F4F4"))
                                .clipShape(Capsule())
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 24)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 40, style: .continuous))
                    .padding(.horizontal, 20)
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
                            .background(Color(hex: "8DC63F")) // Green PRO badge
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
