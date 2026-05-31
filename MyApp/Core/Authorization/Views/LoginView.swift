import SwiftUI

struct LoginView: View {
    @StateObject var viewModel = LoginViewModel()
    @State private var showForgotPassword = false
    @State private var forgotEmail = ""
    @State private var resetSent = false
    @State private var isLoading = false
    
    var body: some View {
        NavigationStack {
            VStack {
                Spacer()
                Image("threads-logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 120, height: 120)
                VStack {
                    TextField("Enter your email", text: $viewModel.email)
                        .autocapitalization(.none)
                        .modifier(TextFieldModifier())
                    
                    SecureField("Enter your password", text: $viewModel.password)
                        .modifier(TextFieldModifier())
                }
                Button {
                    forgotEmail = viewModel.email
                    showForgotPassword = true
                } label: {
                    Text("Forgot password?")
                        .font(.footnote)
                        .fontWeight(.semibold)
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .padding(.trailing, 28)
                        .padding(.vertical, 4)
                }
                Button {
                    Task { try? await viewModel.login()}
                } label: {
                    Text("Login")
                        .modifier(ButtonAuthorization())
                }
                HStack {
                    Rectangle().frame(height: 0.5).foregroundStyle(Color(.systemGray3))
                    Text("or").font(.footnote).foregroundStyle(.gray)
                    Rectangle().frame(height: 0.5).foregroundStyle(Color(.systemGray3))
                }
                .padding(.horizontal, 28)
                .padding(.vertical, 8)
                
                Button {
                    Task { try? await AuthService.shared.signInWithGoogle()}
                } label: {
                    HStack(spacing: 8) {
                        Image("google")
                            .resizable()
                            .frame(width: 20, height: 20)
                        Text("Continue with Google")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundStyle(.black)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                    .padding(.horizontal, 28)
                }
                Spacer()
                Divider()
                
                NavigationLink {
                    RegistrationView().navigationBarBackButtonHidden(true)
                } label: {
                    HStack(spacing: 3) {
                        Text("Don't have an account?")
                        Text("Sign up").fontWeight(.semibold)
                    }
                    .foregroundStyle(.black)
                    .font(.footnote)
                    .padding(.vertical, 16)
                }
            }
        }
        .alert("Reset Password", isPresented: $showForgotPassword) {
            TextField("Your email", text: $forgotEmail)
                .autocapitalization(.none)
            Button("Send") {
                Task {
                    try? await AuthService.shared.resetPassword(email: forgotEmail)
                    resetSent = true
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Enter your email and we'll send you a reset link.")
        }
        .alert("Email sent!", isPresented: $resetSent) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Check your inbox for the password reset link.")
        }
    }
}
#Preview {
    LoginView()
}
