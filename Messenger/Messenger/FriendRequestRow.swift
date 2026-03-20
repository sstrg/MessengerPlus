import SwiftUI

struct FriendRequestRow: View {
    let request: User
    @EnvironmentObject var friendsViewModel: FriendsViewModel
    @State private var isProcessing = false
    
    var body: some View {
        HStack {
          
            Circle()
                .fill(Color(hex: request.avatarColor))
                .frame(width: 50, height: 50)
                .overlay(
                    Text(request.fullName.prefix(1))
                        .font(.title2)
                        .foregroundColor(.white)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(request.fullName)
                    .font(.headline)
                
                Text("@\(request.username)")
                    .font(.caption)
                    .foregroundColor(.gray)
                
                Text("Хочет добавить вас в друзья")
                    .font(.caption2)
                    .foregroundColor(.blue)
            }
            
            Spacer()
            
            if isProcessing {
                ProgressView()
                    .scaleEffect(0.8)
            } else {
                HStack(spacing: 12) {
                    Button(action: acceptRequest) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                            .font(.title2)
                    }
                    
                    Button(action: declineRequest) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.red)
                            .font(.title2)
                    }
                }
            }
        }
        .padding(.vertical, 8)
    }
    
    private func acceptRequest() {
        isProcessing = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            friendsViewModel.acceptFriendRequest(request)
            isProcessing = false
        }
    }
    
    private func declineRequest() {
        isProcessing = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            friendsViewModel.declineFriendRequest(request)
            isProcessing = false
        }
    }
}
