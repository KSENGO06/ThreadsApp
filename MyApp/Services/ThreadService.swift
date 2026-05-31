import Foundation
import Firebase
import FirebaseFirestore
import FirebaseAuth

struct ThreadService {
    static func deleteThread(_ thread: Thread) async throws {
        guard let uid = Auth.auth().currentUser?.uid, uid == thread.ownerUid else { return }
        try await Firestore.firestore().collection("threads").document(thread.id).delete()
    }
    
    static func updateThread(_ thread: Thread, newCaption: String) async throws {
        guard let uid = Auth.auth().currentUser?.uid, uid == thread.ownerUid else { return }
        try await Firestore.firestore().collection("threads").document(thread.id).updateData([
            "cation": newCaption
        ] )
    }
    
    static func uploadThread (caption: String, imageUrl: String?) async throws {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        let thread = Thread (
            id: NSUUID().uuidString,
            ownerUid: uid,
            caption: caption,
            timestamp: Timestamp(),
            likes: 0,
            imageUrl: imageUrl
        )
        guard let data = try? Firestore.Encoder().encode(thread) else { return}
        try await Firestore.firestore()
            .collection("threads")
            .document(thread.id)
            .setData(data)
    }
    static func fetchThreads () async throws -> [Thread] {
        let snapshot = try await Firestore.firestore()
            .collection("threads")
            .order(by: "timestamp", descending: true)
            .getDocuments()
        print("DEBUG: Found \(snapshot.documents.count) documents")
        var threads = snapshot.documents.compactMap { doc -> Thread? in
            do {
                let thread = try doc.data(as: Thread.self)
                return thread
            } catch {
                print("DEBUG: Failed to decode thread: \(error)")
                print("DEBUG: Raw data: \(doc.data())")
                return nil
            }
        }
        print("DEBUG: Decoded \(threads.count) threads")
        for i in 0 ..< threads.count {
            let uid = threads[i].ownerUid
            let userSnapshot = try await Firestore.firestore()
                .collection("users").document(uid).getDocument()
            threads[i].user = try? userSnapshot.data(as: User.self)
        }
        return threads
    }
}
