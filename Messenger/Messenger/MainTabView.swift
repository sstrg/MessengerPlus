import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            ChatsListView()
                .tabItem {
                    Image(systemName: "message.fill")
                    Text("Чаты")
                }
            
            FriendsListView()
                .tabItem {
                    Image(systemName: "person.2.fill")
                    Text("Друзья")
                }
            
            ProfileView()
                .tabItem {
                    Image(systemName: "person.fill")
                    Text("Профиль")
                }
        }
    }
}
