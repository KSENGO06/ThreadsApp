import SwiftUI
import Kingfisher
import FirebaseAuth
import FirebaseFirestore

struct ThredCell: View {
    let thread: Thread
    var onDelete: (() -> Void)? = nil
    var onUpdate: (() -> Void)? = nil
    var isEmbedded: Bool = false
    
    @State private var isLiked = false
    @State private var likeCount = 0
    
    @State private var showMenu = false
    @State private var showEditSheet = false
    @State private var showDeleteConfirm = false
    
    private var isCurrentUser: Bool {
        thread.ownerUid == Auth.auth().currentUser?.uid
    }
    
    private var timestampString: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: thread.timestamp.dateValue(), relativeTo: Date())
    }
    
    var body: some View {
        VStack {
            HStack(alignment: .top, spacing: 12) {
                NavigationLink(destination: profileDestination) {
                    CircularProfileImageView(user: thread.user, size: .small)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                       
                        NavigationLink(destination: profileDestination) {
                            Text(thread.user?.username ?? "")
                                .font(.footnote)
                                .fontWeight(.semibold)
                                .foregroundStyle(.black)
                        }
                        Spacer()
                        Text(timestampString)
                            .font(.caption)
                            .foregroundStyle(Color(.systemGray3))
                        Button {
                            if isCurrentUser { showMenu = true }
                        } label: {
                            Image(systemName: "ellipsis")
                                .foregroundColor(Color(.darkGray))
                        }
                    }
                    Text(thread.caption)
                        .font(.footnote)
                        .multilineTextAlignment(.leading)
                    
                    if let imageUrl = thread.imageUrl, let url = URL(string: imageUrl) {
                        KFImage(url)
                            .resizable()
                            .scaledToFill()
                            .frame(maxWidth: .infinity)
                            .frame(height: 200)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            .padding(.top, 4)
                    }
                    
                    HStack(spacing: 16) {
                        Button {
                            Task { try? await toggleLike() }
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: isLiked ? "heart.fill" : "heart")
                                    .foregroundStyle(isLiked ? .red : .black)
                                if likeCount > 0 {
                                    Text("\(likeCount)").font(.caption).foregroundStyle(.gray)
                                }
                            }
                        }
                        NavigationLink(destination: ThreadDetailView(thread: thread)) {
                            HStack(spacing: 4) {
                                Image(systemName: "bubble.right")
                                if let count = thread.replyCount, count > 0 {
                                    Text("\(count)").font(.caption).foregroundStyle(.gray)
                                }
                            }
                            .foregroundColor(.black)
                        }
                        
                        Button { } label: {
                            Image(systemName: "arrow.rectanglepath")
                        }
                        Button { } label: {
                            Image(systemName: "paperplane")
                        }
                    }
                    .foregroundColor(.black)
                    .padding(.vertical, 8)
                }
            }
            Divider()
        }
        .padding()
        .buttonStyle(.plain)
        .onAppear {
            likeCount = thread.likes
            Task { isLiked = (try? await LikeService.checIfUserLikedThread(thread)) ?? false }
        }
        
        NavigationLink(destination: EditThreadView(thread: thread) { onUpdate?() }, isActive: $showEditSheet) {
            EmptyView()
        }
        
        .confirmationDialog("", isPresented: $showMenu, titleVisibility: .hidden) {
            Button("Edit") { showEditSheet = true }
            Button("Delete", role: .destructive) { showDeleteConfirm = true }
            Button("Cancel", role: .cancel) {}
        }
        .alert("Delete Thread?", isPresented: $showDeleteConfirm) {
            Button("Delete", role: .destructive) {
                Task {
                    try? await ThreadService.deleteThread(thread)
                    onDelete?()
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This action cannot be undone.")
        }
    }
    
    
    @ViewBuilder
    private var profileDestination: some View {
        if let user = thread.user {
            if user.id == Auth.auth().currentUser?.uid {
                CurrentUserProfileView()
            } else {
                ProfileView(user: user)
            }
        }
    }
    
    private func toggleLike() async throws {
        if isLiked {
            isLiked = false; likeCount -= 1
            try await LikeService.unlikeThread(thread)
        } else {
            isLiked = true; likeCount += 1
            try await LikeService.likeThread(thread)
        }
    }
}

#Preview {
    ThredCell(thread: DeveloperPreview.shared.thread)
}
