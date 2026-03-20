import Foundation
import Combine

class AuthViewModel: ObservableObject {
    @Published var currentUser: User?
    @Published var isLoggedIn = false
    @Published var errorMessage: String?
    
    private let userManager = UserManager.shared
    
    init() {
        checkAuthStatus()
    }
    
    func register(username: String, fullName: String) {
        guard !username.isEmpty, !fullName.isEmpty else {
            errorMessage = "Заполните все поля"
            return
        }
        
        let existingUser = userManager.registeredUsers.first { $0.username == username.lowercased() }
        if existingUser != nil {
            errorMessage = "Пользователь с таким ником уже существует"
            return
        }
        
        userManager.createUser(username: username, fullName: fullName)
        currentUser = userManager.currentUser
        isLoggedIn = true
    }
    
    func login(username: String) {
        guard !username.isEmpty else {
            errorMessage = "Введите имя пользователя"
            return
        }
        
      
        if let existingUser = userManager.registeredUsers.first(where: { $0.username == username.lowercased() }) {
            
            var updatedUser = existingUser
            updatedUser.isOnline = true
            updatedUser.status = "Онлайн"
            currentUser = updatedUser
            isLoggedIn = true
        } else {
            errorMessage = "Пользователь не найден"
        }
    }
    
    func logout() {
        currentUser = nil
        isLoggedIn = false
        UserDefaults.standard.removeObject(forKey: "currentUser")
    }
    
    func updateProfile(name: String, status: String) {
        currentUser?.fullName = name
        currentUser?.status = status
        if let user = currentUser {
            userManager.registerUser(user)
        }
    }
    
    private func checkAuthStatus() {
        if let user = userManager.currentUser {
            currentUser = user
            isLoggedIn = true
        }
    }
}
