import Foundation
import FirebaseFirestore

struct Reply: Identifiable, Codable, Hashable {
    let id: String
    let threadID: String
    let ownerID: String
    let caption: String
    let timestamp:Timestamp
    var user: User?
    
    enum CodingKeys: String, CodingKey {
        case id, threadID, ownerID, caption, timestamp
    }
}
