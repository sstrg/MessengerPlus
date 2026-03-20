import SwiftUI

struct SearchUserView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var friendsViewModel: FriendsViewModel
    @State private var searchText = ""
    @State private var searchResults: [User] = []
    @State private var isSearching = false
    
    var body: some View {
        NavigationView {
            VStack {
               
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                    
                    TextField("Поиск по имени пользователя...", text: $searchText)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .autocapitalization(.none)
                        .onSubmit {
                            performSearch()
                        }
                    
                    if !searchText.isEmpty {
                        Button(action: {
                            searchText = ""
                            searchResults = []
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.gray)
                        }
                    }
                    
                    Button("Найти") {
                        performSearch()
                    }
                    .foregroundColor(.blue)
                }
                .padding()
                
                if isSearching {
                    Spacer()
                    ProgressView("Поиск...")
                    Spacer()
                } else {
                    List {
                        if searchResults.isEmpty && !searchText.isEmpty {
                            HStack {
                                Spacer()
                                VStack(spacing: 10) {
                                    Image(systemName: "person.slash")
                                        .font(.largeTitle)
                                        .foregroundColor(.gray)
                                    Text("Пользователь не найден")
                                        .foregroundColor(.gray)
                                    Text("Проверьте правильность написания")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                                .padding()
                                Spacer()
                            }
                        } else {
                            ForEach(searchResults) { user in
                                UserSearchResultRow(user: user, onAdd: {
                                    friendsViewModel.addFriendByUsername(user)
                                    dismiss()
                                })
                            }
                        }
                    }
                }
            }
            .navigationTitle("Поиск пользователей")
            .navigationBarItems(trailing: Button("Закрыть") { dismiss() })
        }
    }
    
    private func performSearch() {
        guard !searchText.isEmpty else { return }
        
        isSearching = true
        
      
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            searchResults = UserManager.shared.searchUsers(by: searchText)
            isSearching = false
        }
    }
}

struct UserSearchResultRow: View {
    let user: User
    let onAdd: () -> Void
    @State private var isAdded = false
    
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
            
            Button(action: {
                onAdd()
                isAdded = true
            }) {
                if isAdded {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                        .font(.title2)
                } else {
                    Image(systemName: "person.badge.plus")
                        .foregroundColor(.blue)
                        .font(.title2)
                }
            }
            .disabled(isAdded)
        }
        .padding(.vertical, 4)
    }
}
// MARK: - Color + Hex support
import SwiftUI

extension Color {
    init(hex: String) {
        let r, g, b, a: CGFloat
        let cleaned = hex.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "#", with: "")
            .uppercased()

        func component(_ start: Int, _ length: Int) -> CGFloat {
            let startIndex = cleaned.index(cleaned.startIndex, offsetBy: start)
            let endIndex = cleaned.index(startIndex, offsetBy: length)
            let substring = String(cleaned[startIndex..<endIndex])
            let value = UInt64(substring, radix: 16) ?? 0
            return CGFloat(value) / CGFloat((1 << (length * 4)) - 1)
        }

        switch cleaned.count {
        case 6:
            a = 1.0
            r = component(0, 2)
            g = component(2, 2)
            b = component(4, 2)
        case 8: // AARRGGBB
            a = component(0, 2)
            r = component(2, 2)
            g = component(4, 2)
            b = component(6, 2)
        default:
            self = .gray
            return
        }

        self = Color(.sRGB, red: r, green: g, blue: b, opacity: a)
    }
}

