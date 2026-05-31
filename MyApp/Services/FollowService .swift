import Foundation
import Firebase
import FirebaseFirestore
import FirebaseAuth

struct FollowService {
    
    static func followUser(_ uid: String) async throws {
        guard let currentUid = Auth.auth().currentUser?.uid else { return }
        let db = Firestore.firestore()
        
        try await db.collection("users").document(uid).collection("user-followers").document(currentUid).setData([:])
        try await db.collection("users").document(currentUid).collection("user-following").document(uid).setData([:])
        try await db.collection("users").document(uid).updateData(["followersCount": FieldValue.increment(Int64(1))])
        try await db.collection("users").document(currentUid).updateData(["followingCount": FieldValue.increment(Int64(1))])
        try await NotificationService.uploadNotification(toUid: uid, type: .follow, thread: nil)
    }
    
    static func unfollowUser(_ uid: String) async throws {
        guard let currentUid = Auth.auth().currentUser?.uid else { return }
        let db = Firestore.firestore()
        
        try await db.collection("users").document(uid).collection("user-followers").document(currentUid).delete()
        try await db.collection("users").document(currentUid).collection("user-following").document(uid).delete()
        try await db.collection("users").document(uid).updateData(["followersCount": FieldValue.increment(Int64(-1))])
        try await db.collection("users").document(currentUid).updateData(["followingCount": FieldValue.increment(Int64(-1))])
    }
    static func checkIfFollowed(_ uid: String) async throws -> Bool {
        guard let currentUid = Auth.auth().currentUser?.uid else { return false }
        let doc = try await Firestore.firestore()
            .collection("users").document(uid)
            .collection("user-followers").document(currentUid)
            .getDocument()
        return doc.exists
    }
    
}
