import SwiftUI

struct RegistrationView: View {
    @StateObject var viewModel = RegistrationViewModel()
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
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
                if let error = viewModel.emailError {
                    errorText(error)
                }
                SecureField("Enter your password", text:$viewModel.password)
                    .modifier(TextFieldModifier())
                if !viewModel.password.isEmpty && !viewModel.password.isEmpty {
                    VStack(alignment: .leading, spacing: 2) {
                        ForEach(viewModel.passwordErrors, id: \.self) { error in
                            HStack(spacing: 4) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(.red)
                                    .font(.caption2)
                                Text(error)
                                    .font(.caption)
                                    .foregroundStyle(.red)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 28)
                }
                if !viewModel.password.isEmpty && viewModel.passwordErrors.isEmpty {
                    HStack(spacing: 4) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                            .font(.caption2)
                        Text("Password is strong")
                            .font(.caption)
                            .foregroundStyle(.green)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 28)
                }
                
                TextField("Enter your full name", text: $viewModel.fullName)
                    .autocapitalization(.none)
                    .modifier(TextFieldModifier())
                
                TextField("Enter your user name", text: $viewModel.userName)
                    .autocapitalization(.none)
                    .modifier(TextFieldModifier())
                if let error = viewModel.userNameError {
                    errorText(error)
                }
            }
            Button {
                Task {
                    try await viewModel.createUser()
                }
            } label: {
                Text("Sign up")
                    .modifier(ButtonAuthorization())
                    .opacity(viewModel.isFormValid ? 1 : 0.5)
            }
            .disabled(!viewModel.isFormValid)
            .padding(.vertical)
            
            Spacer()

            HStack {
                Rectangle().frame(height: 0.5).foregroundStyle(Color(.systemGray3))
                Text("or").font(.footnote).foregroundStyle(.gray)
                Rectangle().frame(height: 0.5).foregroundStyle(Color(.systemGray3))
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 4)
            
            
            Button {
                Task { try? await AuthService.shared.signInWithGoogle() }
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
            Button {
                dismiss()
            } label: {
                HStack(spacing: 3) {
                    Text("Already have an account?")
                    Text("Sign in")
                        .fontWeight(.semibold)
                }
                .foregroundStyle(.black)
                .font(.footnote)
            }
            .padding(.vertical, 16)
        }
    }
    @ViewBuilder
    private func errorText(_ text: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: "xmark.circle.fill")
                .foregroundStyle(.red)
                .font(.caption2)
            Text(text)
                .font(.caption)
                .foregroundStyle(.red)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 28)
    }
}

#Preview {
    RegistrationView()
}
