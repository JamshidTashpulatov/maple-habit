import SwiftUI

struct AIChatView: View {
    @Binding var isPresented: Bool

    @StateObject private var viewModel = AIChatViewModel()

    @State private var inputText: String = ""

    // Sidebar & Toast State
    @State private var isShowingSidebar: Bool = false
    @State private var toastMessage: String? = nil
    @State private var toastOpacity: Double = 0

    // Keyboard Focus
    @FocusState private var isInputFocused: Bool

    var body: some View {
        ZStack(alignment: .leading) {
            // Main Chat Content
            VStack(spacing: 0) {
                // Top Bar
                VStack(spacing: 0) {
                    DragIndicator()
                        .padding(.top, 16)
                        .padding(.bottom, 20)

                    HStack {
                        Button(action: {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                isShowingSidebar = true
                            }
                        }) {
                            Image("lines")
                        }

                        Spacer()

                        Text("Maple AI")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.black)

                        Spacer()

                        Button(action: {
                            Task { await viewModel.startNewSession() }
                        }) {
                            Image("plus")
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 16)
                }
                .background(Color.white)

                // Chat Area
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(spacing: 24) {
                            ForEach(viewModel.messages) { message in
                                if message.isUser {
                                    UserMessageBubble(text: message.text)
                                        .id(message.id)
                                } else {
                                    if message.isTypingInfo {
                                        AITypingIndicator()
                                            .id(message.id)
                                    } else {
                                        AIMessageBubble(text: message.text, onCopy: {
                                            UIPasteboard.general.string = message.text
                                            showToast("Copied to clipboard")
                                        }, onLike: {
                                            showToast("Feedback is appreciated")
                                        }, onDislike: {
                                            showToast("Feedback is appreciated")
                                        })
                                        .id(message.id)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 16)
                        .padding(.bottom, 16)
                    }
                    .onChange(of: viewModel.messages) { _ in
                        if let lastMessage = viewModel.messages.last {
                            withAnimation {
                                proxy.scrollTo(lastMessage.id, anchor: .bottom)
                            }
                        }
                    }
                }

                // Bottom Input
                HStack(spacing: 12) {
                    TextField("Send a message", text: $inputText)
                        .font(.system(size: 15))
                        .focused($isInputFocused)
                        .padding(.leading, 20)
                        .padding(.vertical, 16)
                        .onSubmit { sendMessage() }

                    Button(action: sendMessage) {
                        Image("send")
                            .renderingMode(.template)
                            .foregroundColor(inputText.trimmed().isEmpty ? Color.gray : Color.black)
                            .padding(.trailing, 20)
                    }
                    .disabled(inputText.trimmed().isEmpty || viewModel.isLoading)
                }
                .background(Color.black.opacity(0.05))
                .clipShape(Capsule())
                .padding(.horizontal, 24)
                .padding(.bottom, 16)
            }
            .background(Color.white)

            // Sidebar Overlay
            if isShowingSidebar {
                Color.overlayColor
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            isShowingSidebar = false
                        }
                    }
                    .zIndex(10)

                SidebarDrawer(
                    isShowing: $isShowingSidebar,
                    sessions: viewModel.sessions,
                    onSelectSession: { session in
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            isShowingSidebar = false
                        }
                        Task { await viewModel.openSession(session) }
                    },
                    onDeleteSession: { session in
                        Task { await viewModel.deleteSession(session) }
                    },
                    onNewChat: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            isShowingSidebar = false
                        }
                        Task { await viewModel.startNewSession() }
                    }
                )
                .transition(.move(edge: .leading))
                .zIndex(11)
            }

            // Toast Overlay
            if let toast = toastMessage {
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        ToastView(message: toast)
                        Spacer()
                    }
                    .padding(.bottom, 100)
                    .opacity(toastOpacity)
                }
                .zIndex(20)
                .allowsHitTesting(false)
            }

            // Error Toast
            if let errorMsg = viewModel.errorMessage {
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        ToastView(message: errorMsg)
                        Spacer()
                    }
                    .padding(.bottom, 100)
                }
                .zIndex(20)
                .allowsHitTesting(false)
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                        viewModel.errorMessage = nil
                    }
                }
            }
        }
        .onAppear {
            Task {
                // Load session list for sidebar
                await viewModel.loadSessions()
                // Auto-start a new session if no sessions exist yet
                if viewModel.sessions.isEmpty {
                    await viewModel.startNewSession()
                } else if viewModel.currentSessionId == nil {
                    // Resume the most recent session
                    await viewModel.openSession(viewModel.sessions[0])
                }
            }
        }
    }

    // MARK: - Actions

    private func sendMessage() {
        let text = inputText.trimmed()
        guard !text.isEmpty else { return }
        isInputFocused = false
        inputText = ""
        Task { await viewModel.sendMessage(text) }
    }

    private func showToast(_ message: String) {
        toastMessage = message
        withAnimation { toastOpacity = 1 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            withAnimation { toastOpacity = 0 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                if toastOpacity == 0 { toastMessage = nil }
            }
        }
    }
}

// MARK: - Components

struct UserMessageBubble: View {
    let text: String

    var body: some View {
        HStack {
            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(text)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.black)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .background(Color.accentGreenColor)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

                Circle()
                    .fill(Color.accentGreenColor)
                    .frame(width: 8, height: 8)
                    .padding(.trailing, 8)
            }
            .frame(maxWidth: UIScreen.main.bounds.width * 0.75, alignment: .trailing)
        }
    }
}

struct AIMessageBubble: View {
    let text: String
    var onCopy: () -> Void = {}
    var onLike: () -> Void = {}
    var onDislike: () -> Void = {}

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 12) {
                parseMarkdown(text)
                    .font(.system(size: 15, weight: .regular))
                    .foregroundColor(.black)
                    .lineSpacing(4)

                HStack(spacing: 16) {
                    Button(action: onCopy) { Image(systemName: "doc.on.doc").font(.system(size: 14)).foregroundColor(.gray) }
                    Button(action: onLike) { Image(systemName: "hand.thumbsup").font(.system(size: 14)).foregroundColor(.gray) }
                    Button(action: onDislike) { Image(systemName: "hand.thumbsdown").font(.system(size: 14)).foregroundColor(.gray) }
                }
            }
            .frame(maxWidth: UIScreen.main.bounds.width * 0.85, alignment: .leading)

            Spacer()
        }
    }

    /// Parses markdown (**bold**, ### headers) into styled SwiftUI Text
    private func parseMarkdown(_ input: String) -> Text {
        // 1. Strip markdown header markers (###, ##, #) — just show the text as bold
        var cleaned = input
        // Replace "### text" at the start of lines with just the text (will be caught by ** if present, or shown plain)
        cleaned = cleaned.replacingOccurrences(
            of: "(?m)^#{1,3}\\s+",
            with: "",
            options: .regularExpression
        )

        // 2. Parse **bold** markers (supports content with newlines inside)
        let pattern = "\\*\\*([\\s\\S]+?)\\*\\*"
        guard let regex = try? NSRegularExpression(pattern: pattern) else {
            return Text(cleaned)
        }

        let nsString = cleaned as NSString
        let matches = regex.matches(in: cleaned, range: NSRange(location: 0, length: nsString.length))

        if matches.isEmpty {
            return Text(cleaned)
        }

        var result = Text("")
        var currentIndex = 0

        for match in matches {
            let fullRange = match.range
            let contentRange = match.range(at: 1)

            // Text before the bold marker
            if fullRange.location > currentIndex {
                let beforeRange = NSRange(location: currentIndex, length: fullRange.location - currentIndex)
                result = result + Text(nsString.substring(with: beforeRange))
            }

            // Bold text
            let boldContent = nsString.substring(with: contentRange)
            result = result + Text(boldContent).bold()

            currentIndex = fullRange.location + fullRange.length
        }

        // Remaining text after the last bold marker
        if currentIndex < nsString.length {
            let remaining = nsString.substring(from: currentIndex)
            result = result + Text(remaining)
        }

        return result
    }
}

struct AITypingIndicator: View {
    @State private var animationOffset: CGFloat = 0

    var body: some View {
        HStack {
            HStack(spacing: 4) {
                ForEach(0..<3) { index in
                    Circle()
                        .fill(Color.accentGreenColor)
                        .frame(width: 8, height: 8)
                        .offset(y: animationOffset)
                        .animation(
                            Animation.easeInOut(duration: 0.6)
                                .repeatForever()
                                .delay(0.2 * Double(index)),
                            value: animationOffset
                        )
                }
            }
            .padding(.vertical, 16)
            .onAppear { animationOffset = -4 }

            Spacer()
        }
    }
}

// MARK: - Sidebar Drawer

struct SidebarDrawer: View {
    @Binding var isShowing: Bool
    let sessions: [ChatSessionResponse]
    var onSelectSession: (ChatSessionResponse) -> Void
    var onDeleteSession: (ChatSessionResponse) -> Void
    var onNewChat: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Recent chats")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.gray)
                        .padding(.horizontal, 16)
                        .padding(.top, 60)
                        .padding(.bottom, 4)

                    if sessions.isEmpty {
                        Text("No chats yet")
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(Color.gray)
                            .padding(.horizontal, 16)
                            .padding(.top, 8)
                    } else {
                        ForEach(sessions) { session in
                            HStack {
                                Text(session.title)
                                    .font(.system(size: 14, weight: .regular))
                                    .foregroundColor(.black)
                                    .lineLimit(1)
                                Spacer()
                                Button(action: { onDeleteSession(session) }) {
                                    Image(systemName: "trash")
                                        .font(.system(size: 12))
                                        .foregroundColor(.gray)
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(Color(UIColor.systemGray6))
                            .cornerRadius(12)
                            .padding(.horizontal, 8)
                            .contentShape(Rectangle())
                            .onTapGesture { onSelectSession(session) }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            Spacer()

            Button(action: onNewChat) {
                HStack {
                    Image(systemName: "plus")
                    Text("New chat")
                }
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(Color.black)
                .clipShape(Capsule())
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
        }
        .frame(width: UIScreen.main.bounds.width * 0.75)
        .background(Color.white)
        .clipShape(CustomCorners(corners: [.topRight, .bottomRight], radius: 32))
        .ignoresSafeArea()
    }
}

// MARK: - Toast View

struct ToastView: View {
    let message: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: message.contains("Copied") ? "doc.on.doc" : "hand.thumbsup")
                .font(.system(size: 14))
            Text(message)
                .font(.system(size: 14, weight: .medium))
        }
        .foregroundColor(.black)
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(Color.white)
        .clipShape(Capsule())
        .shadow(color: Color.black.opacity(0.1), radius: 10, y: 5)
    }
}

// MARK: - Helpers

struct CustomCorners: Shape {
    var corners: UIRectCorner
    var radius: CGFloat

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
}

extension String {
    func trimmed() -> String {
        return self.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

#Preview {
    AIChatView(isPresented: .constant(true))
}
