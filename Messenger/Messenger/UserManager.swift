import Foundation
import Combine
import MultipeerConnectivity

class UserManager: ObservableObject {
    @Published var currentUser: User?
    @Published var users: [String: User] = [:]
    @Published var registeredUsers: [User] = []
    
    static let shared = UserManager()
    
    private init() {
        loadCurrentUser()
        loadRegisteredUsers()
    }
    
    func createUser(username: String, fullName: String) {
        let user = User(
            id: UIDevice.current.identifierForVendor?.uuidString ?? UUID().uuidString,
            username: username.lowercased(),
            fullName: fullName,
            status: "Онлайн",
            isOnline: true,
            peerID: UIDevice.current.name,
            avatarColor: randomColor()
        )
        currentUser = user
        saveCurrentUser(user)
        registerUser(user)
    }
    
    func getUser(for peerID: MCPeerID) -> User {
      
        if let existingUser = users.values.first(where: { $0.peerID == peerID.displayName }) {
            return existingUser
        }
        
      
        if let registeredUser = registeredUsers.first(where: { $0.peerID == peerID.displayName }) {
            users[registeredUser.id] = registeredUser
            return registeredUser
        }
        
   
        let user = User(
            id: UUID().uuidString,
            username: peerID.displayName.replacingOccurrences(of: " ", with: "").lowercased(),
            fullName: peerID.displayName,
            status: "Онлайн",
            isOnline: true,
            peerID: peerID.displayName,
            avatarColor: randomColor()
        )
        users[user.id] = user
        return user
    }
    
    func searchUsers(by username: String) -> [User] {
        guard !username.isEmpty else { return [] }
        
        let searchTerm = username.lowercased()
        return registeredUsers.filter { user in
            user.username.contains(searchTerm) ||
            user.fullName.lowercased().contains(searchTerm)
        }
    }
    
    func registerUser(_ user: User) {
                if !registeredUsers.contains(where: { $0.username == user.username }) {
            registeredUsers.append(user)
            saveRegisteredUsers()
        }
    }
    
    func addUserManually(username: String, fullName: String) -> User? {
                if let existingUser = registeredUsers.first(where: { $0.username == username.lowercased() }) {
            return existingUser
        }
        
      
        let newUser = User(
            id: UUID().uuidString,
            username: username.lowercased(),
            fullName: fullName,
            status: "Оффлайн",
            isOnline: false,
            peerID: nil,
            avatarColor: randomColor()
        )
        
        registeredUsers.append(newUser)
        saveRegisteredUsers()
        return newUser
    }
    
    func updateUserStatus(username: String, isOnline: Bool, peerID: String?) {
        if let index = registeredUsers.firstIndex(where: { $0.username == username.lowercased() }) {
            registeredUsers[index].isOnline = isOnline
            registeredUsers[index].peerID = peerID
            saveRegisteredUsers()
        }
    }
    
    private func randomColor() -> String {
        let colors = ["#FF6B6B", "#4ECDC4", "#45B7D1", "#96CEB4", "#FFEAA7", "#DDA0DD", "#98D8C8", "#F7B05E"]
        return colors.randomElement() ?? "#FF6B6B"
    }
    
    private func saveCurrentUser(_ user: User) {
        if let data = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(data, forKey: "currentUser")
        }
    }
    
    private func loadCurrentUser() {
        if let data = UserDefaults.standard.data(forKey: "currentUser"),
           let user = try? JSONDecoder().decode(User.self, from: data) {
            currentUser = user
        }
    }
    
    private func saveRegisteredUsers() {
        if let data = try? JSONEncoder().encode(registeredUsers) {
            UserDefaults.standard.set(data, forKey: "registeredUsers")
        }
    }
    
    private func loadRegisteredUsers() {
        if let data = UserDefaults.standard.data(forKey: "registeredUsers"),
           let users = try? JSONDecoder().decode([User].self, from: data) {
            registeredUsers = users
        } else {
      
            addSampleUsers()
        }
    }
    
    private func addSampleUsers() {
        let sampleUsers = [
            User(id: UUID().uuidString, username: "alex", fullName: "Алексей Иванов", status: "Онлайн", isOnline: false, peerID: nil, avatarColor: "#FF6B6B"),
            User(id: UUID().uuidString, username: "maria", fullName: "Мария Петрова", status: "Онлайн", isOnline: false, peerID: nil, avatarColor: "#4ECDC4"),
            User(id: UUID().uuidString, username: "dmitry", fullName: "Дмитрий Сидоров", status: "Был вчера", isOnline: false, peerID: nil, avatarColor: "#45B7D1"),
            User(id: UUID().uuidString, username: "elena", fullName: "Елена Смирнова", status: "Онлайн", isOnline: false, peerID: nil, avatarColor: "#96CEB4"),
            User(id: UUID().uuidString, username: "sergey", fullName: "Сергей Козлов", status: "Отошел", isOnline: false, peerID: nil, avatarColor: "#FFEAA7")
        ]
        registeredUsers.append(contentsOf: sampleUsers)
        saveRegisteredUsers()
    }
}
