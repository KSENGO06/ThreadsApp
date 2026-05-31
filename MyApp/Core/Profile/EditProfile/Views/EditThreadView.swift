import SwiftUI

struct EditThreadView: View {
    let thread: Thread
    var onSave: () -> Void
    @State private var caption: String
    @Environment (\.dismiss) var dismiss
    
    init(thread: Thread, onSave: @escaping () -> Void) {
        self.thread = thread
        self.onSave = onSave
        _caption = State(initialValue: thread.caption)
    }
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 12) {
                HStack (alignment: .top) {
                    CircularProfileImageView(user: thread.user, size: .small)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(thread.user?.username ?? "")
                            .font(.footnote)
                            .fontWeight(.semibold)
                        
                        TextField("Edit threasd...", text: $caption, axis: .vertical)
                            .font(.footnote)
                    }
                }
                Spacer()
            }
            .padding()
            .navigationTitle("Edit Thread")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {dismiss()}
                        .font(.subheadline)
                        .foregroundStyle(.black)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        Task {
                            try? await ThreadService.updateThread(thread, newCaption: caption)
                            onSave()
                            dismiss()
                        }
                    }
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(caption.isEmpty ? .gray : .black)
                    .disabled(caption.isEmpty)
                }
            }
        }
    }
}

