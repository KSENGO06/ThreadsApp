import SwiftUI

struct ProfileHeaderView: View {
    var user: User?
    
    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(user?.fullname ?? "")
                        .font(.title2)
                        .fontWeight(.semibold)
                    Text(user?.username ?? "")
                        .font(.subheadline)
                }
                
                if let bio = user?.bio, !bio.isEmpty {
                    Text(bio)
                        .font(.footnote)
                }
                HStack(spacing: 16) {
                    HStack(spacing: 4) {
                        Text("\(user?.followingCountValue ?? 0)")
                            .fontWeight(.semibold)
                        Text("followers")
                            .foregroundStyle(.gray)
                    }
                    .font(.footnote)
                    HStack(spacing: 4) {
                        Text("\(user?.followersCountValue ?? 0)")
                            .fontWeight(.semibold)
                        Text("following")
                            .foregroundStyle(.gray)
                    }
                    .font(.footnote)
                }
            }
            Spacer()
            CircularProfileImageView(user: user, size: .madium)
        }
    }
}
