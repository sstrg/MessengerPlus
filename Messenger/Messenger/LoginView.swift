import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var username = ""
    @State private var isRegistering = false
    @State private var showError = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                Image(systemName: "message.fill")
                    .resizable()
                    .frame(width: 100, height: 100)
                    .foregroundColor(.blue)
                
                Text("Messenger")
                    .font(.largeTitle)
                    .bold()
                
                VStack(spacing: 15) {
                    TextField("Имя пользователя (ник)", text: $username)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .autocapitalization(.none)
                        .textContentType(.username)
                }
                .padding(.horizontal)
                
                Button(action: login) {
                    Text("Войти")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .padding(.horizontal)
                
                Button(action: { isRegistering = true }) {
                    Text("Создать аккаунт")
                        .foregroundColor(.blue)
                }
                .sheet(isPresented: $isRegistering) {
                    RegisterView()
                }
            }
            .padding()
            .alert("Ошибка", isPresented: $showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(authViewModel.errorMessage ?? "Неизвестная ошибка")
            }
        }
    }
    
    private func login() {
        authViewModel.login(username: username)
        if authViewModel.errorMessage != nil {
            showError = true
        }
    }
}
