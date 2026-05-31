import SwiftUI
import _PhotosUI_SwiftUI

struct UploadThredView: View {
    @State private var caption = ""
    @Environment(\.dismiss) var dismiss
    @StateObject var viewModel = UploadThredViewModel()
    var body: some View {
        NavigationStack {
            VStack {
                HStack(alignment: .top) {
                    CircularProfileImageView(user: viewModel.currentUser, size: .small)
                    VStack (alignment: .leading,spacing: 8) {
                        Text(viewModel.currentUser?.username ?? "")
                            .fontWeight(.semibold)
                        TextField("Start a thread...", text: $caption, axis: .vertical)
                        if let image = viewModel.threadImage {
                            ZStack(alignment: .topLeading) {
                                image
                                    .resizable()
                                    .scaledToFill()
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 200)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                                Button {
                                    viewModel.selectedItem = nil
                                    viewModel.threadImage = nil
                                } label: {
                                    Image(systemName:  "xmark.circle.fill")
                                        .foregroundStyle(.white)
                                        .background(Color(.black).opacity(0.5))
                                        .clipShape(Circle())
                                        .padding(6)
                                }
                            }
                        }
                        PhotosPicker(selection: $viewModel.selectedItem,
                                     matching: .images) {
                            HStack(spacing: 4) {
                                Image(systemName: "photo")
                                Text("Add photo")
                                    .font(.footnote)
                            }
                            .foregroundStyle(.gray)
                        }
                    }
                    .font(.footnote)
                    Spacer()
                    if !caption.isEmpty {
                        Button {
                            caption = ""
                        } label: {
                            Image(systemName: "xmark")
                                .resizable()
                                .frame(width: 12, height: 12)
                                .foregroundStyle(.gray)
                        }
                    }
                }
                Spacer()
            }
            .padding()
            .navigationTitle("New Thread")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Text("Cancel")
                            .font(.footnote)
                            .foregroundStyle(.black)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        Task {
                            try? await viewModel.uploadThread(caption: caption)
                            dismiss()
                        }
                    } label: {
                        Text("Post")
                            .opacity(caption.isEmpty ? 0.5 : 1.0)
                            .disabled(caption.isEmpty)
                            .font(.footnote)
                            .fontWeight(.semibold)
                            .foregroundStyle(.black)
                    }
                    .disabled(caption.isEmpty)
                }
            }
        }
    }
}
