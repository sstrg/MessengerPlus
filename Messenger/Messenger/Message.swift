import Foundation

struct Message: Identifiable, Codable {
    let id: String
    let senderId: String
    let receiverId: String
    var content: String
    var timestamp: Date
    var isRead: Bool
    var isDelivered: Bool
}
