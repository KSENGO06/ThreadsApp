import Foundation
import FirebaseFirestore
import Combine

class UserContentlistViewModel: ObservableObject {
    @Published var threads = [Thread]()
    let user: User
    init(user: User) {
        self.user = user
        Task { await fetchUserThreads() }
    }
    
    @MainActor
    func fetchUserThreads() async {
        do {
            let snapshot = try await Firestore.firestore()
                .collection("threads")
                .whereField("ownerUid", isEqualTo: user.id)
                .getDocuments()  
            
            var fetched = snapshot.documents.compactMap { try? $0.data(as: Thread.self) }
            for i in 0 ..< fetched.count {
                fetched[i].user = user
            }
            self.threads = fetched.sorted { $0.timestamp.dateValue() > $1.timestamp.dateValue() }
            
        } catch {
            print("DEBUG: Failed to fetch user threads \(error.localizedDescription)")
        }
    }
}
