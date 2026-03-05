import SwiftUI
import Combine

@MainActor
final class AIChatViewModel: ObservableObject {

    // MARK: - Published State

    @Published var messages: [ChatMessage] = []
    @Published var sessions: [ChatSessionResponse] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil

    // MARK: - Private State

    private(set) var currentSessionId: String? = nil

    /// User identifier — stored in UserDefaults so it persists between launches.
    let userId: String = {
        let key = "maple_habit_user_id"
        if let existing = UserDefaults.standard.string(forKey: key) {
            return existing
        }
        let newId = UUID().uuidString
        UserDefaults.standard.set(newId, forKey: key)
        return newId
    }()

    // MARK: - Session Management

    /// Loads all previous sessions for the sidebar.
    func loadSessions() async {
        do {
            sessions = try await AIService.listSessions(userId: userId)
        } catch {
            errorMessage = "Couldn't load sessions"
        }
    }

    /// Creates a fresh session and clears the message list.
    func startNewSession() async {
        do {
            let session = try await AIService.createSession(userId: userId)
            currentSessionId = session.id
            messages = []
            // Prepend to sidebar list
            sessions.insert(session, at: 0)
        } catch {
            errorMessage = "Couldn't create a new chat"
        }
    }

    /// Opens an existing session and loads its history.
    func openSession(_ session: ChatSessionResponse) async {
        currentSessionId = session.id
        messages = []
        isLoading = true
        defer { isLoading = false }

        do {
            let history = try await AIService.fetchHistory(sessionId: session.id)
            messages = history.compactMap { msg in
                guard msg.role != "system" else { return nil }
                return ChatMessage(text: msg.content, isUser: msg.role == "user")
            }
        } catch {
            errorMessage = "Couldn't load chat history"
        }
    }

    /// Deletes a session from both the backend and the local list.
    func deleteSession(_ session: ChatSessionResponse) async {
        do {
            try await AIService.deleteSession(sessionId: session.id)
            sessions.removeAll { $0.id == session.id }
            if currentSessionId == session.id {
                currentSessionId = nil
                messages = []
            }
        } catch {
            errorMessage = "Couldn't delete session"
        }
    }

    // MARK: - Send Message

    func sendMessage(_ text: String) async {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        // Ensure we have an active session
        if currentSessionId == nil {
            await startNewSession()
            guard currentSessionId != nil else { return }
        }

        // Optimistically append user message to UI
        let userMsg = ChatMessage(text: trimmed, isUser: true)
        messages.append(userMsg)

        // Show typing indicator
        let typingId = UUID()
        let typingMsg = ChatMessage(id: typingId, text: "", isUser: false, isTypingInfo: true)
        messages.append(typingMsg)

        isLoading = true
        defer { isLoading = false }

        do {
            let response = try await AIService.sendMessage(
                sessionId: currentSessionId!,
                userId: userId,
                message: trimmed
            )

            // Remove typing indicator and append real AI response
            messages.removeAll { $0.id == typingId }
            let aiMsg = ChatMessage(text: response.aiMessage.content, isUser: false)
            messages.append(aiMsg)

            // Update session title in sidebar if it was auto-derived
            if let idx = sessions.firstIndex(where: { $0.id == currentSessionId }) {
                let old = sessions[idx]
                let updated = ChatSessionResponse(
                    id: old.id,
                    userId: old.userId,
                    title: response.sessionTitle,
                    createdAt: old.createdAt,
                    updatedAt: old.updatedAt
                )
                sessions[idx] = updated
            }

        } catch {
            messages.removeAll { $0.id == typingId }
            errorMessage = "Failed to get a response. Please try again."
        }
    }
}
