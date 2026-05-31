import Foundation
import Firebase
import FirebaseAuth
import Combine
import FirebaseFirestore
import GoogleSignIn

class AuthService:ObservableObject {
    
    @Published var userSession: FirebaseAuth.User?
    static let shared = AuthService()
    
    init() {
        self.userSession = Auth.auth().currentUser
    }
    
    @MainActor
    func login(with email: String, password: String) async throws {
        do {
            let result = try await Auth.auth().signIn(withEmail: email, password: password)
            self.userSession = result.user
            try await UserService.shared.fetchCurrentUser()
        } catch {
            print("DEBUG: Failed to create user with error \(error.localizedDescription)")
        }
    }
    
    @MainActor
    func createUser(withEmail email: String, password: String, fullName: String, userName: String) async throws {
        do {
            let result = try await Auth.auth().createUser(withEmail: email, password: password)
            self.userSession = result.user
            try await uploadUserData(withEmail: email, fullName: fullName, userName: userName, id: result.user.uid)
        } catch {
            print("DEBUG: Failed to create user with error \(error.localizedDescription)")
        }
    }
    
    @MainActor
    
    func signInWithGoogle() async throws {
        print("DEBUG: Starting Google Sign-In")
        
        guard let clientID = FirebaseApp.app()?.options.clientID else {
            print("DEBUG: No clientID found")
            return
        }
        let config = GIDConfiguration(clientID: clientID)
        GIDSignIn.sharedInstance.configuration = config
        guard let windowScene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: { $0.activationState == .foregroundActive }),
              let rootVC = windowScene.keyWindow?.rootViewController else {
            print("DEBUG: No rootViewController found")
            return
        }
        print("DEBUG: Got rootVC, presenting Google Sign-In")
        do {
            let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: rootVC)
            guard let idToken = result.user.idToken?.tokenString else { return }
            
            let credential = GoogleAuthProvider.credential(
                withIDToken: idToken,
                accessToken: result.user.accessToken.tokenString
            )
            let authResult = try await Auth.auth().signIn(with: credential)
            let uid = authResult.user.uid
            
            let snapshot = try await Firestore.firestore().collection("users").document(uid).getDocument()
            self.userSession = authResult.user
            
            if snapshot.exists {
                try await UserService.shared.fetchCurrentUser()
            } else {
                let email = authResult.user.email ?? ""
                let fullName = result.user.profile?.name ?? ""
                let userName = email.components(separatedBy: "@").first ?? ""
                try await uploadUserData(withEmail: email, fullName: fullName, userName: userName, id: uid)
            }
            print("DEBUG: Google Sign-In successful")
        } catch {
            print("DEBUG: Google Sign-In error: \(error.localizedDescription)")
        }
    }
    
    func resetPassword(email: String) async throws {
        try await Auth.auth().sendPasswordReset(withEmail: email)
        print("DEBUG: Password reset email sent to \(email)")
    }
    
    func signOut() {
        try? Auth.auth().signOut()
        self.userSession = nil
        UserService.shared.reset()
    }
    
    @MainActor
    private func uploadUserData(withEmail email: String, fullName: String, userName: String, id: String) async throws {
        let user = User(id: id, fullname: fullName, email: email, username: userName, profileImageUrl: nil, bio: "")
        guard let userData = try? Firestore.Encoder().encode(user) else { return }
        try await Firestore.firestore().collection("users").document(id).setData(userData)
        UserService.shared.currentUser = user
    }
}
