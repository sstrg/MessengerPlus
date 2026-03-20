import SwiftUI
import MultipeerConnectivity

struct AddFriendView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var friendsViewModel: FriendsViewModel
    @EnvironmentObject var multipeerService: MultipeerService
    
    var body: some View {
        NavigationView {
            List {
                if friendsViewModel.availableUsers.isEmpty {
                    Text("Поиск пользователей...")
                        .foregroundColor(.gray)
                        .frame(maxWidth: .infinity, alignment: .center)
                } else {
                    ForEach(friendsViewModel.availableUsers, id: \.self) { peer in
                        HStack {
                            Circle()
                                .fill(Color.blue.opacity(0.3))
                                .frame(width: 40, height: 40)
                                .overlay(
                                    Text(peer.displayName.prefix(1))
                                        .foregroundColor(.blue)
                                )
                            
                            VStack(alignment: .leading) {
                                Text(peer.displayName)
                                    .font(.headline)
                                Text("Доступен")
                                    .font(.caption)
                                    .foregroundColor(.green)
                            }
                            
                            Spacer()
                            
                            Button("Отправить заявку") {
                                friendsViewModel.sendFriendRequest(to: peer)
                                dismiss()
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    }
                }
            }
            .navigationTitle("Найти друзей")
            .navigationBarItems(trailing: Button("Закрыть") { dismiss() })
        }
    }
}
