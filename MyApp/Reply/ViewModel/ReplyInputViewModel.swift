import Foundation
import Combine

class ReplyInputViewModel: ObservableObject {
    @Published var currentUser: User?
    private var cancellables: Set<AnyCancellable> = []
    
    init() {
        UserService.shared.$currentUser.sink { [weak self ] user in
            self?.currentUser = user
        }
        .store(in: &cancellables)
    }
}
