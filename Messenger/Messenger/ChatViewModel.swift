import Foundation
import Combine
import MultipeerConnectivity

class ChatViewModel: ObservableObject {
    @Published var chats: [Chat] = []
    @Published var currentChat: Chat?
    
    private var multipeerService: MultipeerService?
    private var currentUser: User?
    private var cancellables = Set<AnyCancellable>()
    
    func setup(service: MultipeerService, user: User) {
        self.multipeerService = service
        self.currentUser = user
        
        multipeerService?.onMessageReceived = { [weak self] message, peerID in
            self?.handleReceivedMessage(message, from: peerID)
        }
        
        multipeerService?.onUserConnected = { [weak self] peerID in
            self?.handleUserConnected(peerID)
        }
        
        multipeerService?.onUserDisconnected = { [weak self] peerID in
            self?.handleUserDisconnected(peerID)
        }
    }
    
    func createChat(with user: User, peerID: MCPeerID) {
        let chat = Chat(
            id: UUID().uuidString,
            user: user,
            lastMessage: nil,
            unreadCount: 0,
            messages: []
        )
        
        if !chats.contains(where: { $0.user.id == user.id }) {
            chats.append(chat)
        }
    }
    
    func sendMessage(_ text: String, to chat: Chat) {
        guard let currentUser = currentUser,
              let multipeerService = multipeerService else { return }
        
        let message = Message(
            id: UUID().uuidString,
            senderId: currentUser.id,
            receiverId: chat.user.id,
            content: text,
            timestamp: Date(),
            isRead: false,
            isDelivered: false
        )
        
        if let index = chats.firstIndex(where: { $0.id == chat.id }) {
            chats[index].messages.append(message)
            chats[index].lastMessage = message
        }
        
        if let peerID = findPeerID(for: chat.user) {
            multipeerService.sendMessage(message, to: peerID)
        }
    }
    
    func getMessages(for chat: Chat) -> [Message] {
        return chat.messages
    }
    
    private func handleReceivedMessage(_ message: Message, from peerID: MCPeerID) {
        DispatchQueue.main.async {
            let user = UserManager.shared.getUser(for: peerID)
            
            if let index = self.chats.firstIndex(where: { $0.user.id == user.id }) {
                self.chats[index].messages.append(message)
                self.chats[index].lastMessage = message
                if self.currentChat?.id != self.chats[index].id {
                    self.chats[index].unreadCount += 1
                }
            } else {
                let newChat = Chat(
                    id: UUID().uuidString,
                    user: user,
                    lastMessage: message,
                    unreadCount: 1,
                    messages: [message]
                )
                self.chats.append(newChat)
            }
        }
    }
    
    private func handleUserConnected(_ peerID: MCPeerID) {
        let user = UserManager.shared.getUser(for: peerID)
        createChat(with: user, peerID: peerID)
    }
    
    private func handleUserDisconnected(_ peerID: MCPeerID) {
        DispatchQueue.main.async {
            let user = UserManager.shared.getUser(for: peerID)
            if let index = self.chats.firstIndex(where: { $0.user.id == user.id }) {
                self.chats[index].user.isOnline = false
            }
        }
    }
    
    private func findPeerID(for user: User) -> MCPeerID? {
        guard let peerName = user.peerID else { return nil }
        return multipeerService?.connectedPeers.first { $0.displayName == peerName }
    }
    
    func markAsRead(chat: Chat) {
        if let index = chats.firstIndex(where: { $0.id == chat.id }) {
            chats[index].unreadCount = 0
        }
    }
}
