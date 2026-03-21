import Foundation

// MARK: - Response Types

struct ChatSessionResponse: Codable, Identifiable {
    let id: String
    let userId: String
    let title: String
    let createdAt: String
    let updatedAt: String

    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case userId, title, createdAt, updatedAt
    }
}

struct BackendMessage: Codable {
    let id: String?
    let role: String   
    let content: String
    let createdAt: String?

    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case role, content, createdAt
    }
}

struct SendMessageResponse: Codable {
    let userMessage: BackendMessage
    let aiMessage: BackendMessage
    let sessionTitle: String
}

struct SessionListResponse: Codable {
    let sessions: [ChatSessionResponse]
}

struct CreateSessionResponse: Codable {
    let session: ChatSessionResponse
}

struct HistoryResponse: Codable {
    let title: String
    let messages: [BackendMessage]
}

// MARK: - AIService

final class AIService {

    static let baseURL = "https://maple-habit-backend-production.up.railway.app/api/chat"

    // MARK: - Create Session

    static func createSession(userId: String) async throws -> ChatSessionResponse {
        let url = URL(string: "\(baseURL)/sessions")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: ["userId": userId])

        let (data, _) = try await URLSession.shared.data(for: request)
        let decoded = try JSONDecoder().decode(CreateSessionResponse.self, from: data)
        return decoded.session
    }

    // MARK: - List Sessions

    static func listSessions(userId: String) async throws -> [ChatSessionResponse] {
        let url = URL(string: "\(baseURL)/sessions/\(userId)")!
        let (data, _) = try await URLSession.shared.data(from: url)
        let decoded = try JSONDecoder().decode(SessionListResponse.self, from: data)
        return decoded.sessions
    }

    // MARK: - Delete Session

    static func deleteSession(sessionId: String) async throws {
        let url = URL(string: "\(baseURL)/sessions/\(sessionId)")!
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        _ = try await URLSession.shared.data(for: request)
    }

    // MARK: - Fetch History

    static func fetchHistory(sessionId: String) async throws -> [BackendMessage] {
        let url = URL(string: "\(baseURL)/sessions/\(sessionId)/messages")!
        let (data, _) = try await URLSession.shared.data(from: url)
        let decoded = try JSONDecoder().decode(HistoryResponse.self, from: data)
        return decoded.messages
    }

    // MARK: - Send Message

    static func sendMessage(sessionId: String, userId: String, message: String) async throws -> SendMessageResponse {
        let url = URL(string: "\(baseURL)/sessions/\(sessionId)/messages")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: [
            "userId": userId,
            "message": message
        ])
        request.timeoutInterval = 30

        let (data, response) = try await URLSession.shared.data(for: request)

        if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode != 200 {
            throw URLError(.badServerResponse)
        }

        return try JSONDecoder().decode(SendMessageResponse.self, from: data)
    }

    // MARK: - Generate Habits

    static func generateHabits(userId: String, quizResults: [String: String]) async throws -> [HabitModel] {
        let url = URL(string: "https://maple-habit-backend-production.up.railway.app/api/habits/generate")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: [
            "userId": userId,
            "quizResults": quizResults
        ])
        request.timeoutInterval = 45 // AI generation might take longer

        let (data, response) = try await URLSession.shared.data(for: request)

        if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode != 200 {
            throw URLError(.badServerResponse)
        }

        struct HabitsResponse: Codable {
            let habits: [HabitModel]
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let decoded = try decoder.decode(HabitsResponse.self, from: data)
        return decoded.habits
    }
}
