import Foundation
import Combine

class RegistrationViewModel:ObservableObject {
    @Published  var email: String = ""
    @Published  var password: String = ""
    @Published  var fullName: String = ""
    @Published  var userName: String = ""
    
    var emailError: String? {
        guard !email.isEmpty else {return nil}
        let emailRegex = #"^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#
        let valid = NSPredicate(format: "SELF MATCHES %@", emailRegex).evaluate(with: email)
        return valid ? nil : "Enter a valid email address"
    }
    
    var passwordErrors: [String] {
        var errors: [String] = []
        if password.count < 6 { errors.append("At least 6 characters") }
        if !password.contains(where: { $0.isUppercase }) { errors.append("At least one uppercase letter (A-Z)") }
        if !password.contains(where: { $0.isLowercase }) { errors.append("At least one lowercase letter (a-z)") }
        if !password.contains(where: { $0.isNumber }) { errors.append("At least one number (0-9)") }
        return errors
    }
    
    var userNameError: String? {
        guard !userName.isEmpty else { return nil }
        if userName.contains(" ") { return "Username cannot contain spaces" }
        if userName.count < 3 { return "At least 3 characters" }
        return nil
    }
    
    var isFormValid: Bool {
        emailError == nil && !email.isEmpty &&
        passwordErrors.isEmpty && !password.isEmpty &&
        !fullName.isEmpty &&
        userNameError == nil && !userName.isEmpty
    }
    
    @MainActor
    func createUser() async throws {
        try await AuthService.shared.createUser(
            withEmail: email,
            password: password,
            fullName: fullName,
            userName: userName)
    }
}
