import Foundation
import Firebase
import FirebaseFirestore
import FirebaseAuth

struct LikeService {
    static func likeThread(_ thread: Thread) async throws {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        let threadRef = Firestore.firestore().collection("threads").document(thread.id)
        
        try await threadRef.collection("thread-likes").document(uid).setData([:])
        try await threadRef.updateData(["likes": FieldValue.increment(Int64(1))])
        try await NotificationService.uploadNotification(toUid: thread.ownerUid, type: .like, thread: thread)
    }
    
    static func unlikeThread(_ thread: Thread) async throws {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        let threadRef = Firestore.firestore().collection("threads").document(thread.id)
        try await threadRef.collection("thread-likes").document(uid).delete()
        try await threadRef.updateData(["likes": FieldValue.increment(Int64(-1))])
    }
    
    static func checIfUserLikedThread(_ thread: Thread) async throws -> Bool {
        guard let uid = Auth.auth().currentUser?.uid else { return  false }
        let doc = try await Firestore.firestore()
            .collection("threads").document(thread.id)
            .collection("thread-likes").document(uid)
            .getDocument()
        return doc.exists
    }
}
