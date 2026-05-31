import SwiftUI
import FirebaseCore
import FirebaseAuth

struct ReplyCell: View {
    let reply: Reply
    
    private var timestampString: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: reply.timestamp.dateValue(), relativeTo: Date())
    }
    
    var body: some View {
        VStack {
            HStack(alignment: .top,spacing: 12) {
                NavigationLink (destination: destinationProfile) {
                    CircularProfileImageView(user: reply.user, size: .small)
                }
                VStack(alignment: .leading,spacing: 4) {
                    HStack {
                        NavigationLink(destination: destinationProfile) {
                            Text(reply.user?.username ?? "")
                                .font(.footnote)
                                .fontWeight(.semibold)
                        }
                        Spacer()
                        Text(timestampString)
                            .font(.caption)
                            .foregroundStyle(Color(.systemGray3))
                    }
                    Text(reply.caption)
                        .font(.footnote).multilineTextAlignment(.leading)
                    
                }
            }
            Divider()
        }
        .padding()
    }
    @ViewBuilder
    private var destinationProfile: some View {
        if let user = reply.user {
            if user.id == Auth.auth().currentUser?.uid {
                CurrentUserProfileView()
            } else {
                ProfileView(user: user)
            }
        }
    }
}
