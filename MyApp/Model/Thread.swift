import Foundation
import FirebaseFirestore

struct Thread: Identifiable, Codable, Hashable {
    let id: String
    let ownerUid: String
    let caption: String
    let timestamp: Timestamp
    var likes: Int
    var user: User?
    var replyCount: Int?
    var imageUrl: String?
    var didLike: Bool? = false

    enum CodingKeys: String, CodingKey {
        case id
        case ownerUid
        case caption
        case timestamp
        case likes
        case replyCount
        case imageUrl
    }
}
