import SwiftUI
import FirebaseCore
import Firebase
import FirebaseFirestore

struct ThreadDetailView: View {
    let thread: Thread
    @State private var replies = [Reply]()
    @State private var replyText = ""
    @FocusState private var isInputFocused: Bool
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(alignment: .leading, spacing: 0) {
                ThredCell(thread: thread, isEmbedded: true)
                
                if !replies.isEmpty {
                    Text("Replies")
                        .font(.footnote)
                        .fontWeight(.semibold)
                        .foregroundStyle(.gray)
                        .padding(.horizontal)
                        .padding(.top, 4)
                }
                
                ForEach(replies) { reply in
                    ReplyCell(reply: reply)
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            replyInputBar
        }
        .navigationTitle("Thread")
        .navigationBarTitleDisplayMode(.inline)
        .task { await fetchReplies() }
        .onTapGesture { isInputFocused = false }
    }
    
    private var replyInputBar: some View {
        HStack(spacing: 12) {
            CircularProfileImageView(user: UserService.shared.currentUser, size: .xSmal)
            
            TextField("Add a reply...", text: $replyText)
                .font(.footnote)
                .focused($isInputFocused)
            
            if !replyText.isEmpty {
                Button {
                    Task {
                        try? await ReplyService.uploasReply(caption: replyText, thread: thread)
                        replyText = ""
                        isInputFocused = false
                        await fetchReplies()
                    }
                } label: {
                    Text("Post")
                        .font(.footnote)
                        .fontWeight(.semibold)
                        .foregroundStyle(.black)
                }
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
        .background(Color(.systemBackground))
        .overlay(Divider(), alignment: .top)
    }
    
    private func fetchReplies() async {
        do {
            var fetched = try await ReplyService.fetchReplies(forThread: thread)
            for i in 0 ..< fetched.count {
                let uid = fetched[i].ownerID
                let snapshot = try await Firestore.firestore().collection("users").document(uid).getDocument()
                fetched[i].user = try? snapshot.data(as: User.self)
            }
            replies = fetched
        } catch {
            print("DEBUG: Failed to fetch replies \(error)")
        }
    }
}

#Preview {
    ThreadDetailView(thread: DeveloperPreview.shared.thread)
}
