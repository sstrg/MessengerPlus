import Foundation
import Combine
import MultipeerConnectivity

class FriendsViewModel: ObservableObject {
    @Published var onlineFriends: [User] = []
    @Published var availableUsers: [MCPeerID] = []
    @Published var friendRequests: [User] = []
    @Published var friends: [User] = []
    
    private var multipeerService: MultipeerService?
    private var cancellables = Set<AnyCancellable>()
    
    func setup(service: MultipeerService) {
        self.multipeerService = service
        
        multipeerService?.$availablePeers
            .receive(on: DispatchQueue.main)
            .sink { [weak self] peers in
                self?.availableUsers = peers
                self?.updateOnlineStatus()
            }
            .store(in: &cancellables)
        
        loadFriends()
    }
    
    func sendFriendRequest(to peerID: MCPeerID) {
        multipeerService?.invitePeer(peerID)
    }
    
    func addFriendByUsername(_ user: User) {
        // Добавляем пользователя в друзья
        if !friends.contains(where: { $0.id == user.id }) {
            var newFriend = user
            newFriend.isOnline = checkIfOnline(user)
            friends.append(newFriend)
            saveFriends()
            
            if newFriend.isOnline {
                onlineFriends.append(newFriend)
            }
        }
    }
    
    func addFriendManually(username: String, fullName: String) -> Bool {
        if let user = UserManager.shared.addUserManually(username: username, fullName: fullName) {
            addFriendByUsername(user)
            return true
        }
        return false
    }
    
    func acceptFriendRequest(_ user: User) {
        if !friends.contains(where: { $0.id == user.id }) {
            var updatedUser = user
            updatedUser.isOnline = checkIfOnline(user)
            friends.append(updatedUser)
            if updatedUser.isOnline {
                onlineFriends.append(updatedUser)
            }
            saveFriends()
        }
        friendRequests.removeAll { $0.id == user.id }
    }
    
    func declineFriendRequest(_ user: User) {
        friendRequests.removeAll { $0.id == user.id }
    }
    
    func removeFriend(_ user: User) {
        friends.removeAll { $0.id == user.id }
        onlineFriends.removeAll { $0.id == user.id }
        saveFriends()
    }
    
    private func updateOnlineStatus() {
        // Обновляем статус онлайн для друзей
        for peer in multipeerService?.connectedPeers ?? [] {
            if let index = friends.firstIndex(where: { $0.peerID == peer.displayName }) {
                if !friends[index].isOnline {
                    friends[index].isOnline = true
                    if !onlineFriends.contains(where: { $0.id == friends[index].id }) {
                        onlineFriends.append(friends[index])
                    }
                }
            }
        }
        
        for index in friends.indices {
            if friends[index].isOnline {
                if let peerID = friends[index].peerID,
                   !(multipeerService?.connectedPeers.contains { $0.displayName == peerID } ?? false) {
                    friends[index].isOnline = false
                    onlineFriends.removeAll { $0.id == friends[index].id }
                }
            }
        }
        
        saveFriends()
    }
    
    private func checkIfOnline(_ user: User) -> Bool {
        guard let peerID = user.peerID else { return false }
        return multipeerService?.connectedPeers.contains { $0.displayName == peerID } ?? false
    }
    
    private func saveFriends() {
        if let data = try? JSONEncoder().encode(friends) {
            UserDefaults.standard.set(data, forKey: "friends")
        }
    }
    
    private func loadFriends() {
        if let data = UserDefaults.standard.data(forKey: "friends"),
           let loadedFriends = try? JSONDecoder().decode([User].self, from: data) {
            friends = loadedFriends
            onlineFriends = friends.filter { $0.isOnline }
        }
    }
}
