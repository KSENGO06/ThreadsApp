import Foundation
import Combine
import PhotosUI
import SwiftUI

class CurrentUserProfileViewModel: ObservableObject {
    @Published var currentUser: User?
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        setupSubscribes()
        Task {
            try? await UserService.shared.fetchCurrentUser()
        }
    }
    
    private func setupSubscribes() {
        UserService.shared.$currentUser.sink { [weak self ] user in
            self?.currentUser = user
        }.store(in: &cancellables)
    }
    
}
