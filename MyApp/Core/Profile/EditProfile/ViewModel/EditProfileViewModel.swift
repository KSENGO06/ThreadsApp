import SwiftUI
import Combine
import PhotosUI
import FirebaseAuth
import FirebaseStorage
import Firebase

class EditProfileViewModel:ObservableObject {
    @Published var selectedItem: PhotosPickerItem? {
        didSet{ Task { await loadImage() } }
    }
    
    @Published var profileImage: Image?
    private var uiImage: UIImage?
    
    func updateUserData(bio: String) async throws {
        print("DEBUG: updateUserData called with bio: \(bio)")
        try await updateProfileImage()
        try await updateBio(bio: bio)
    }
    
    @MainActor
    private  func loadImage() async {
        guard let item = selectedItem else {return}
        guard let data = try? await item.loadTransferable(type: Data.self) else {return}
        guard let uiImage = UIImage(data: data) else {return}
        self.uiImage = uiImage
        self.profileImage = Image(uiImage: uiImage)
    }
    
    private func updateProfileImage()async throws {
        guard let image = self.uiImage else  { return }
        guard  let imageUrl = try? await ImageUploader.uploadImage(image) else {return}
        try await   UserService.shared.updateUserProfileImage(withImageUrl: imageUrl)
    }
    
    private func updateBio(bio: String) async throws {
        guard let uid = Auth.auth().currentUser?.uid else {
            print("DEBUG: No uid")
            return
        }
        do {
            try await Firestore.firestore().collection("users").document(uid).updateData([
                "bio": bio
            ])
            print("DEBUG: Bio saved - \(bio)")
            try await UserService.shared.fetchCurrentUser()
        } catch {
            print("DEBUG: Failed to save bio \(error)")
        }
        
    }
}
