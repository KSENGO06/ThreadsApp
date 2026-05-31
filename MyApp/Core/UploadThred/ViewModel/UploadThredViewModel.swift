import Foundation
import SwiftUI
import _PhotosUI_SwiftUI
import Combine

class UploadThredViewModel: ObservableObject {
    @Published var currentUser: User?
    @Published var selectedItem: PhotosPickerItem? {
        didSet { Task { await loadImage() } }
    }
    @Published var threadImage: Image?
    private var uiImage: UIImage?
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        UserService.shared.$currentUser
            .sink { [weak self] user in self?.currentUser = user }
            .store(in: &cancellables)
    }
    
    @MainActor
    private func loadImage() async {
        guard let item = selectedItem else { return }
        guard let data = try? await item.loadTransferable(type: Data.self) else { return }
        guard let uiImage = UIImage(data: data) else { return }
        self.uiImage = uiImage
        self.threadImage = Image(uiImage: uiImage)
    }
    
    func uploadThread(caption: String) async throws {
        var imageUrl: String? = nil
        if let uiImage {
            print("DEBUG: Uploading image...") // ← додай
            imageUrl = try? await ImageUploader.uploadImage(uiImage)
            print("DEBUG: Image url = \(imageUrl ?? "nil")")
        } else {
            print("DEBUG: No image selected") 
        }
        try await ThreadService.uploadThread(caption: caption, imageUrl: imageUrl)
    }
}

