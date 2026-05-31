import Foundation
import Firebase
import FirebaseFirestore
import FirebaseAuth

struct ReplyService {
    static func uploasReply(caption: String, thread: Thread) async throws {
        guard  let uid = Auth.auth().currentUser?.uid else { return }
        let reply = Reply(
            id: NSUUID().uuidString,
            threadID: thread.id,
            ownerID: uid,
            caption: caption,
            timestamp: Timestamp())
        guard let data = try? Firestore.Encoder().encode(reply) else { return }
        let db = Firestore.firestore()
        async let _ = db.collection("threads").document(thread.id)
            .collection("thread-replies").document(reply.id).setData(data)
        async let _ = db.collection("replies").document(reply.id).setData(data)
        async let _ = db.collection("threads").document(thread.id)
            .updateData(["replyCount": FieldValue.increment(Int64(1))])
        try await NotificationService.uploadNotification(toUid: thread.ownerUid, type: .reply, thread: thread)
    }
    
    static func fetchReplies(forThread thread: Thread) async throws -> [Reply] {
        let snapshot = try await Firestore.firestore()
            .collection("threads").document(thread.id)
            .collection("thread-replies")
            .order(by: "timestamp", descending: false)
            .getDocuments()
        var replise = snapshot.documents.compactMap{ try? $0.data(as: Reply.self)}
        for i in 0..<replise.count {
            let userDoc = try await Firestore.firestore().collection("users").document(replise[i].ownerID).getDocument()
            replise[i].user = try userDoc.data(as: User.self)
        }
        return replise
    }
    
    static func fetchUserReplies(uid: String) async throws -> [Reply] {
        let snapshot = try await Firestore.firestore()
            .collection("replies")
            .whereField("ownerID", isEqualTo: uid)
            .order(by: "timestamp", descending: false)
            .getDocuments()
        return snapshot.documents.compactMap { try? $0.data(as: Reply.self) }
            .sorted { $0.timestamp.dateValue() > $1.timestamp.dateValue() }
    }
}
