import Foundation

struct User: Identifiable, Codable, Equatable {
    let id: String
    var username: String
    var fullName: String
    var status: String
    var isOnline: Bool
    var peerID: String?
    var avatarColor: String
    
    static func == (lhs: User, rhs: User) -> Bool {
        lhs.id == rhs.id
    }
}
