import Foundation
import Combine

class ActivityViewModel: ObservableObject {
    @Published var notifications = [AppNotification]()
    
    init() {
        Task  { await fetchNotifications()}
    }
    
    @MainActor
    func fetchNotifications() async {
        do {
            notifications = try await NotificationService.fetchNotifications()
        } catch {
            print("DEBUG: Failed to fetch notifications \(error)")
        }
    }
}
