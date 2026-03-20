import SwiftUI
import MultipeerConnectivity

struct FriendsListView: View {
    @EnvironmentObject var friendsViewModel: FriendsViewModel
    @EnvironmentObject var multipeerService: MultipeerService
    @State private var showingAddFriend = false
    @State private var showingSearchUser = false
    @State private var showingManualAdd = false
    
    var body: some View {
        NavigationView {
            List {
          
                if !friendsViewModel.availableUsers.isEmpty {
                    Section("Рядом") {
                        ForEach(friendsViewModel.availableUsers, id: \.self) { peer in
                            NearbyUserRow(peer: peer, onAdd: {
                                friendsViewModel.sendFriendRequest(to: peer)
                            })
                        }
                    }
                }
                
                Section("Друзья (\(friendsViewModel.friends.count))") {
                    if friendsViewModel.friends.isEmpty {
                        HStack {
                            Spacer()
                            VStack(spacing: 10) {
                                Image(systemName: "person.2.slash")
                                    .font(.largeTitle)
                                    .foregroundColor(.gray)
                                Text("У вас пока нет друзей")
                                    .foregroundColor(.gray)
                                Text("Найдите друзей по нику или рядом")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                            .padding()
                            Spacer()
                        }
                    } else {
                        ForEach(friendsViewModel.friends) { friend in
                            FriendRowView(user: friend)
                        }
                        .onDelete { indexSet in
                            for index in indexSet {
                                friendsViewModel.removeFriend(friendsViewModel.friends[index])
                            }
                        }
                    }
                }
                
                
                if !friendsViewModel.friendRequests.isEmpty {
                    Section("Заявки в друзья") {
                        ForEach(friendsViewModel.friendRequests) { request in
                            FriendRequestRow(request: request)
                        }
                    }
                }
            }
            .navigationTitle("Друзья")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    EditButton()
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(action: { showingSearchUser = true }) {
                            Label("Поиск по нику", systemImage: "magnifyingglass")
                        }
                        
                        Button(action: { showingAddFriend = true }) {
                            Label("Рядом", systemImage: "wifi")
                        }
                        
                        Button(action: { showingManualAdd = true }) {
                            Label("Добавить вручную", systemImage: "person.badge.plus")
                        }
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingSearchUser) {
                SearchUserView()
            }
            .sheet(isPresented: $showingAddFriend) {
                AddFriendView()
            }
            .sheet(isPresented: $showingManualAdd) {
                ManualAddFriendView()
            }
        }
    }
}

struct NearbyUserRow: View {
    let peer: MCPeerID
    let onAdd: () -> Void
    @State private var isAdded = false
    
    var body: some View {
        HStack {
            Circle()
                .fill(Color.green.opacity(0.3))
                .frame(width: 50, height: 50)
                .overlay(
                    Text(peer.displayName.prefix(1))
                        .font(.title2)
                        .foregroundColor(.green)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(peer.displayName)
                    .font(.headline)
                
                HStack {
                    Text("рядом")
                        .font(.caption)
                        .foregroundColor(.green)
                    
                    Circle()
                        .fill(Color.green)
                        .frame(width: 6, height: 6)
                }
            }
            
            Spacer()
            
            Button(action: {
                onAdd()
                isAdded = true
            }) {
                if isAdded {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                        .font(.title2)
                } else {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.blue)
                        .font(.title2)
                }
            }
            .disabled(isAdded)
        }
        .padding(.vertical, 4)
    }
}

struct FriendRowView: View {
    let user: User
    
    var body: some View {
        HStack {
            Circle()
                .fill(Color(hex: user.avatarColor))
                .frame(width: 50, height: 50)
                .overlay(
                    Text(user.fullName.prefix(1))
                        .font(.title2)
                        .foregroundColor(.white)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(user.fullName)
                    .font(.headline)
                
                HStack {
                    Text("@\(user.username)")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    if user.isOnline {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 6, height: 6)
                    }
                }
                
                Text(user.status)
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            if user.isOnline {
                Button(action: {
              
                }) {
                    Image(systemName: "message.fill")
                        .foregroundColor(.blue)
                }
            }
        }
        .padding(.vertical, 4)
    }
}
