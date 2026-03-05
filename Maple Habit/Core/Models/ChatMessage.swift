import Foundation

struct ChatMessage: Identifiable, Equatable {
    let id: UUID
    let text: String
    let isUser: Bool
    var isTypingInfo: Bool = false
    
    init(id: UUID = UUID(), text: String, isUser: Bool, isTypingInfo: Bool = false) {
        self.id = id
        self.text = text
        self.isUser = isUser
        self.isTypingInfo = isTypingInfo
    }
}
