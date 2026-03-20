import SwiftUI

struct ManualAddFriendView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var friendsViewModel: FriendsViewModel
    @State private var username = ""
    @State private var fullName = ""
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section("Информация о пользователе") {
                    TextField("Имя пользователя (ник)", text: $username)
                        .autocapitalization(.none)
                        .textContentType(.username)
                    
                    TextField("Полное имя", text: $fullName)
                        .textContentType(.name)
                }
                
                Section {
                    Button(action: addFriend) {
                        Text("Добавить в друзья")
                            .frame(maxWidth: .infinity)
                            .foregroundColor(.white)
                    }
                    .listRowBackground(Color.blue)
                    .disabled(username.isEmpty || fullName.isEmpty)
                }
                
                Section("Подсказка") {
                    Text("Введите никнейм пользователя, чтобы добавить его в друзья. Если пользователь зарегистрирован в системе, он появится в вашем списке друзей.")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            .navigationTitle("Добавить друга")
            .navigationBarItems(trailing: Button("Отмена") { dismiss() })
            .alert("Ошибка", isPresented: $showAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(alertMessage)
            }
        }
    }
    
    private func addFriend() {
        guard !username.isEmpty, !fullName.isEmpty else {
            alertMessage = "Заполните все поля"
            showAlert = true
            return
        }
        
        if friendsViewModel.addFriendManually(username: username, fullName: fullName) {
            dismiss()
        } else {
            alertMessage = "Не удалось добавить пользователя"
            showAlert = true
        }
    }
}
