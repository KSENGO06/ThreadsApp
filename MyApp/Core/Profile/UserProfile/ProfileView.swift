import SwiftUI

struct ProfileView: View {
    let user: User
    @State private var isFollowed = false
    @State private var followerCount = 0
    @State private var path = NavigationPath()
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                ProfileHeaderView(user: updatedUser)
                Button {
                    Task { try? await toggleFollow()}
                } label: {
                    Text(isFollowed ? "Following" : "Follow")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(isFollowed ? .black : .white)
                        .frame(width: 352, height: 32)
                        .background(isFollowed ? Color(.systemGray6) : .black)
                        .cornerRadius(8)
                        .overlay {
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(isFollowed ? Color(.systemGray4): .clear, lineWidth: 1)
                        }
                }
                UserContentListView(user: user, path: $path)
            }
        }
        .navigationTitle(user.username)
        .navigationBarTitleDisplayMode(.inline)
        .padding(.horizontal)
        .onAppear {
            followerCount = user.followersCount ?? 0
            Task { isFollowed = (try? await FollowService.checkIfFollowed(user.id)) ?? false}
        }
    }
    private var updatedUser: User {
        var u = user
        u.followersCount = followerCount
        return u
    }
    private func toggleFollow() async throws {
        if isFollowed {
            isFollowed = false
            followerCount -= 1
            try await FollowService.unfollowUser(user.id)
        } else {
            isFollowed = true
            followerCount += 1
            try await FollowService.followUser(user.id)
        }
    }
}

