import Foundation
import Combine
import Firebase

class LoginViewModel:ObservableObject {
    @Published  var email: String = ""
    @Published  var password: String = ""
    
    @MainActor
    func login() async throws {
        try await AuthService.shared.login(with: email, password: password)
        
    }
}
