import Foundation
import Firebase
import FirebaseFirestore
import FirebaseAuth

struct NotificationService {
    static func uploadNotification(toUid uid: String, type: NotificationType, thread: Thread?)async throws {
        guard let currentUid = Auth.auth().currentUser?.uid else { return }
        guard uid != currentUid else { return }
        let notification = AppNotification(
            id: NSUUID().uuidString,
            uid: uid,
            senderUid: currentUid,
            type: type,
            threadId: thread?.id,
            timestamp: Timestamp())
        guard let data = try? Firestore.Encoder().encode(notification) else { return }
        try await Firestore.firestore()
            .collection("notifications").document(uid)
            .collection("user-notifications").document(notification.id)
            .setData(data)
    }
    static func fetchNotifications() async throws -> [AppNotification] {
        guard let uid = Auth.auth().currentUser?.uid else { return [] }
        let snapshot = try await Firestore.firestore()
            .collection("notifications").document(uid)
            .collection("user-notifications")
            .order(by: "timestamp", descending: true)
            .getDocuments()
        var notifications = snapshot.documents.compactMap { try? $0.data(as: AppNotification.self) }
        for i in 0 ..< notifications.count {
            let senderDoc = try await Firestore.firestore()
                .collection("users").document(notifications[i].senderUid).getDocument()
            notifications[i].sender = try? senderDoc.data(as: User.self)
        }
        return notifications
    }
}
