import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var multipeerService: MultipeerService
    @State private var isEditing = false
    @State private var editedName = ""
    
    var body: some View {
        NavigationView {
            if let user = authViewModel.currentUser {
                VStack(spacing: 20) {
                    Circle()
                        .fill(Color.blue)
                        .frame(width: 120, height: 120)
                        .overlay(
                            Text(user.fullName.prefix(1))
                                .font(.system(size: 50))
                                .foregroundColor(.white)
                        )
                    
                    Text(user.fullName)
                        .font(.title)
                        .bold()
                    
                    Text("@\(user.username)")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    
                    Text(user.status)
                        .font(.body)
                        .padding(.horizontal)
                        .padding(.vertical, 8)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(10)
                    
                    Divider()
                        .padding(.vertical)
                    
                    VStack(alignment: .leading, spacing: 15) {
                        InfoRow(icon: "person", title: "ID", value: user.id)
                        InfoRow(icon: "wifi", title: "Статус", value: multipeerService.isAdvertising ? "Видим для всех" : "Невидим")
                    }
                    .padding(.horizontal)
                    
                    Spacer()
                    
                    Button(action: {
                        if multipeerService.isAdvertising {
                            multipeerService.stopAdvertising()
                        } else {
                            multipeerService.startAdvertising()
                        }
                    }) {
                        Label(
                            multipeerService.isAdvertising ? "Скрыть меня" : "Показать меня",
                            systemImage: multipeerService.isAdvertising ? "eye.slash" : "eye"
                        )
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(multipeerService.isAdvertising ? Color.red : Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                    .padding(.horizontal)
                    
                    Button(action: authViewModel.logout) {
                        Label("Выйти", systemImage: "arrow.right.square")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.gray.opacity(0.2))
                            .foregroundColor(.red)
                            .cornerRadius(10)
                    }
                    .padding(.horizontal)
                }
                .padding()
                .navigationTitle("Профиль")
                .navigationBarTitleDisplayMode(.inline)
            }
        }
    }
}

struct InfoRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 30)
            
            Text(title)
                .foregroundColor(.gray)
            
            Spacer()
            
            Text(value)
                .foregroundColor(.primary)
                .lineLimit(1)
        }
        .font(.subheadline)
    }
}
