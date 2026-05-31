import SwiftUI
import FirebaseCore

struct NotificationCell:View {
    let notification: AppNotification
    
    var body: some View {
        HStack(spacing: 12) {
            CircularProfileImageView(user: notification.sender, size: .small)
            VStack(alignment: .leading,spacing: 2) {
                HStack(spacing: 4) {
                    Text(notification.sender?.username ?? "")
                        .font(.footnote)
                        .fontWeight(.semibold)
                    Text(notification.type.message)
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
                Text(RelativeDateTimeFormatter().localizedString(
                    for: notification.timestamp.dateValue(), relativeTo: Date()))
                .font(.caption)
                .foregroundStyle(Color(.systemGray3))
            }
            Spacer()
            notificationIcon
        }
        .padding(.horizontal)
        .padding(.vertical, 8 )
    }
    
    @ViewBuilder
    private var notificationIcon: some View {
        switch notification.type {
        case .like:
            Image(systemName: "heart.fill").foregroundStyle(.red).font(.subheadline)
        case .follow:
            Image(systemName: "person.fill.checkmark").foregroundStyle(.blue).font(.subheadline)
        case .reply:
            Image(systemName: "bubble.right.fill").foregroundStyle(.gray).font(.subheadline)
            
        }
    }
}

#Preview {
    NotificationCell(notification: DeveloperPreview.shared.notification )
}
