import Foundation
import SwiftUI
import Combine

class FeedViewModel: ObservableObject {
    @Published var threads = [Thread]()
    init() {
        Task { await  fetchThreads()}
    }
    @MainActor
    func fetchThreads() async {
        do {
            self.threads = try await ThreadService.fetchThreads()
        } catch {
            print("DEBUG: Failed to fetch threads \(error.localizedDescription)")
        }
    }
}
