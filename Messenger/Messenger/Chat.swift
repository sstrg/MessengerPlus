import Foundation

struct Chat: Identifiable {
    let id: String
    var user: User
    var lastMessage: Message?
    var unreadCount: Int
    var messages: [Message]
}
