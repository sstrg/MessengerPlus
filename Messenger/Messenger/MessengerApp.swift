import SwiftUI

@main
struct MessengerApp: App {
    @StateObject private var authViewModel = AuthViewModel()
    @StateObject private var chatViewModel = ChatViewModel()
    @StateObject private var friendsViewModel = FriendsViewModel()
    @StateObject private var multipeerService = MultipeerService()
    
    init() {
   
    }
    
    private func setupViewModels() {
        if let user = authViewModel.currentUser {
            chatViewModel.setup(service: multipeerService, user: user)
            friendsViewModel.setup(service: multipeerService)
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authViewModel)
                .environmentObject(chatViewModel)
                .environmentObject(friendsViewModel)
                .environmentObject(multipeerService)
                .onAppear {
                    setupViewModels()
                }
                .onChange(of: authViewModel.currentUser) { newUser in
                    if let user = newUser {
                        chatViewModel.setup(service: multipeerService, user: user)
                        friendsViewModel.setup(service: multipeerService)
                    }
                }
        }
    }
}
