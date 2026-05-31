import SwiftUI
import FirebaseCore

class DeveloperPreview {
    static let shared = DeveloperPreview()
    
    let user = User(
        id: NSUUID().uuidString,
        fullname: "Oksana Grigoriv",
        email: "Oksana@gmail.com",
        username: "Ksengo",
        profileImageUrl: nil,
        bio: "iOS Developer"
    )
    let thread = Thread(
        id: NSUUID().uuidString,
        ownerUid: "123",
        caption: "This is a test thread 🧵",
        timestamp: Timestamp(),
        likes: 10,
        user: User(
            id: "123",
            fullname: "Oksana Grigoriv",
            email: "Oksana@gmail.com",
            username: "Ksengo",
            profileImageUrl: nil,
            bio: "iOS Developer"
        ), replyCount: 3
    )
    let notification = AppNotification(
        id: NSUUID().uuidString,
        uid: "123",
        senderUid: "456",
        type: .like,
        threadId: "789",
        timestamp: Timestamp(),
        sender: User(
            id: "456",
            fullname: "Oksana Grigoriv",
            email: "test@test.com",
            username: "ksengo",
            profileImageUrl: nil,
            bio: "iOS Developer"
        )
    )
}
