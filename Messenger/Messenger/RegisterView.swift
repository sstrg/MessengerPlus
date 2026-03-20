import SwiftUI

struct RegisterView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) var dismiss
    @State private var username = ""
    @State private var fullName = ""
    @State private var showError = false
    
    var body: some View {
        NavigationView {
            Form {
                Section("Регистрация") {
                    TextField("Имя пользователя (ник)", text: $username)
                        .autocapitalization(.none)
                        .textContentType(.username)
                    
                    TextField("Полное имя", text: $fullName)
                        .textContentType(.name)
                }
                
                Section("Информация") {
                    Text("Никнейм будет использоваться для поиска друзей")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            .navigationTitle("Регистрация")
            .navigationBarItems(
                leading: Button("Отмена") { dismiss() },
                trailing: Button("Зарегистрироваться") {
                    if username.isEmpty || fullName.isEmpty {
                        showError = true
                    } else {
                        authViewModel.register(username: username, fullName: fullName)
                        dismiss()
                    }
                }
            )
            .alert("Ошибка", isPresented: $showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("Заполните все поля")
            }
        }
    }
}
