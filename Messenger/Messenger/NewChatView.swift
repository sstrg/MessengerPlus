import SwiftUI
import MultipeerConnectivity

struct NewChatView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var friendsViewModel: FriendsViewModel
    @EnvironmentObject var multipeerService: MultipeerService
    @EnvironmentObject var chatViewModel: ChatViewModel
    @State private var searchText = ""
    
    var body: some View {
        NavigationView {
            List {
                if friendsViewModel.availableUsers.isEmpty {
                    Text("Поиск пользователей...")
                        .foregroundColor(.gray)
                        .frame(maxWidth: .infinity, alignment: .center)
                } else {
                    ForEach(friendsViewModel.availableUsers, id: \.self) { peer in
                        Button(action: { startChat(with: peer) }) {
                            HStack {
                                Circle()
                                    .fill(Color.green.opacity(0.3))
                                    .frame(width: 50, height: 50)
                                    .overlay(
                                        Text(peer.displayName.prefix(1))
                                            .font(.title2)
                                            .foregroundColor(.green)
                                    )
                                
                                VStack(alignment: .leading) {
                                    Text(peer.displayName)
                                        .font(.headline)
                                    Text("Доступен")
                                        .font(.caption)
                                        .foregroundColor(.green)
                                }
                                
                                Spacer()
                                
                                Image(systemName: "plus.circle.fill")
                                    .foregroundColor(.blue)
                                    .font(.title2)
                            }
                        }
                        .foregroundColor(.primary)
                    }
                }
            }
            .navigationTitle("Новый чат")
            .navigationBarItems(trailing: Button("Отмена") { dismiss() })
        }
    }
    
    private func startChat(with peer: MCPeerID) {
        multipeerService.invitePeer(peer)
        dismiss()
    }
}
