import SwiftUI

struct AIChatView: View {
    @Binding var isPresented: Bool
    
    @State private var inputText: String = ""
    @State private var messages: [ChatMessage] = []
    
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
                Capsule()
                    .fill(Color.dragIndicatorColor)
                    .frame(width: 50, height: 4)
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
                        // New chat action
                        messages.removeAll()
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
                        ForEach(messages) { message in
                            if message.isUser {
                                UserMessageBubble(text: message.text)
                                    .id(message.id)
                            } else {
                                if message.isTypingInfo {
                                    AITypingIndicator()
                                        .id(message.id)
                                } else {
                                    AIMessageBubble(text: message.text, onCopy: {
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
                .onChange(of: messages) { _ in
                    if let lastMessage = messages.last {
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
                
                Button(action: sendMessage) {
                    Image("send") // Or a paperplane
                        .renderingMode(.template)
                        .foregroundColor(inputText.isEmpty ? Color.gray : Color.black)
                        .padding(.trailing, 20)
                }
                .disabled(inputText.trimmed().isEmpty)
            }
            .background(Color.black.opacity(0.05))
            .clipShape(Capsule())
            .padding(.horizontal, 24)
            .padding(.bottom, 16) // additional padding for safe area logic applies at edge
        }
            .background(Color.white)
            // Offset main view when sidebar is open? No, typically standard drawer overlays.
            
            // Sidebar Overlay
            if isShowingSidebar {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            isShowingSidebar = false
                        }
                    }
                    .zIndex(10)
                
                SidebarDrawer(isShowing: $isShowingSidebar)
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
        }
        .onAppear {
            if messages.isEmpty {
                // Initialize with history or empty
            }
        }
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
    
    private func sendMessage() {
        let text = inputText.trimmed()
        guard !text.isEmpty else { return }
        
        isInputFocused = false // Dismiss keyboard
        
        let userMsg = ChatMessage(text: text, isUser: true)
        messages.append(userMsg)
        inputText = ""
        
        // Add typing indicator
        let typingId = UUID()
        let typingMsg = ChatMessage(id: typingId, text: "", isUser: false, isTypingInfo: true)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            messages.append(typingMsg)
        }
        
        // Simulate AI response
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            messages.removeAll { $0.id == typingId }
            let aiResponse = "Staying perfect with habits isn't really about willpower — it's about systems, forgiveness, and consistency over intensity. Here's a simple, realistic way to stay up to par (and actually keep going)"
            messages.append(ChatMessage(text: aiResponse, isUser: false))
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
                    .background(Color(hex: "C3FD40"))
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                
                // Small dot tail
                Circle()
                    .fill(Color(hex: "C3FD40"))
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
                Text(text)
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
}

struct AITypingIndicator: View {
    @State private var animationOffset: CGFloat = 0
    
    var body: some View {
        HStack {
            HStack(spacing: 4) {
                ForEach(0..<3) { index in
                    Circle()
                        .fill(Color(hex: "C3FD40"))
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
            .onAppear {
                animationOffset = -4
            }
            
            Spacer()
        }
    }
}

// MARK: - Sidebar Drawer

struct SidebarDrawer: View {
    @Binding var isShowing: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("Habits and lifestyle")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.black)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 16)
                        .background(Color(UIColor.systemGray6))
                        .cornerRadius(12)
                    
                    Text("Living")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(Color.gray)
                        .padding(.horizontal, 16)
                    
                    Text("Vibes and lifestyle choices")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(Color.gray)
                        .padding(.horizontal, 16)
                    
                    Text("Living life to the fullest")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(Color.gray)
                        .padding(.horizontal, 16)
                }
                .padding(.top, 60)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            
            Spacer()
            
            Button(action: {
                isShowing = false
            }) {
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
        // Only round trailing edge corners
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

// Helper to round specific corners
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
