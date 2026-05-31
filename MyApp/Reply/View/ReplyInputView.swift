import SwiftUI

struct ReplyInputView: View {
    let thread: Thread
    @State private var replyText = ""
    @Environment(\.dismiss) var dismiss
    @StateObject var vm = ReplyInputViewModel()
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading,spacing: 12) {
                HStack(alignment: .top, spacing: 12) {
                    CircularProfileImageView(user: thread.user, size: .small)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(thread.user?.username ?? "")
                            .font(.footnote)
                            .fontWeight(.semibold)
                        Text(thread.caption)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
                Divider()
                HStack(alignment: .top, spacing: 12) {
                    CircularProfileImageView(user: vm.currentUser, size: .small)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(vm.currentUser?.username ?? "")
                            .font(.footnote)
                            .fontWeight(.semibold)
                        TextField("Reply to \(thread.user?.username ?? "")...", text: $replyText, axis: .vertical)
                            .font(.footnote)
                    }
                }
                Spacer()
            }
            .padding()
            .navigationTitle("Reply")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .font(.subheadline)
                    .foregroundStyle(.black)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Post") {
                        Task {
                            try? await ReplyService.uploasReply(caption: replyText, thread: thread)
                            dismiss()
                        }
                    }
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(replyText.isEmpty ? .gray : .black)
                    .disabled(replyText.isEmpty)
                }
            }
        }
    }
}

#Preview {
    ReplyInputView(thread: DeveloperPreview.shared.thread)
}
