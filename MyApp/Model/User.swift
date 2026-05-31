import Foundation

struct User: Identifiable, Codable, Hashable {
    let id: String
    let fullname: String
    let email: String
    let username: String
    var profileImageUrl: String?
    var bio: String?
    var followersCount: Int?
    var followingCount: Int?
    var isFollowed: Bool? = false
    var followersCountValue: Int { followersCount ?? 0 }
    var followingCountValue: Int { followingCount ?? 0 }
    
    enum CodingKeys: String, CodingKey {
        case id, fullname, email, username
        case profileImageUrl, bio
        case followersCount, followingCount
    }
}
