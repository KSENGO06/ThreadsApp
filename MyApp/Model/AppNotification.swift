import Foundation
import FirebaseFirestore

enum NotificationType: Int, Codable {
    case like = 0
    case follow = 1
    case reply = 2
    
    var message: String {
        switch self {
        case .like:
            return "liked your thread"
        case .follow:
            return "started following you"
        case .reply:
            return "replied to your thread"
        }
    }
}

struct AppNotification: Identifiable, Codable {
    let id: String
    let uid: String
    let senderUid: String
    let type: NotificationType
    var threadId: String?
    var timestamp: Timestamp
    var sender: User?
    
    enum CodingKeys: String, CodingKey {
        case id, uid, senderUid, type, threadId, timestamp
    }
}
