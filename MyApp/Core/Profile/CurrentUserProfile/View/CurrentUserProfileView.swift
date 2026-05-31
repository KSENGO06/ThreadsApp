import SwiftUI
struct CurrentUserProfileView: View {
    @StateObject var viewModel = CurrentUserProfileViewModel()
    @State private var showEditProfile = false
    @State private var path = NavigationPath()
    
    var body: some View {
        NavigationStack(path: $path) {
            ScrollView(showsIndicators: false) {
                if let currentUser = viewModel.currentUser {
                    VStack(spacing: 20) {
                        ProfileHeaderView(user: currentUser)
                        Button {
                            showEditProfile.toggle()
                        } label: {
                            Text("Edit Profile")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundStyle(.white)
                                .frame(width: 352, height: 32)
                                .background(.black)
                                .cornerRadius(8)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(Color(.systemGray4), lineWidth: 1)
                                )
                        }
                        
                        UserContentListView(user: currentUser, path: $path)
                            .padding(.vertical, 8)
                    }
                }
            }
            .navigationDestination(for: Thread.self) { thread in
                ThreadDetailView(thread: thread)
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        AuthService.shared.signOut()
                    } label: {
                        Image(systemName: "line.3.horizontal")
                    }
                }
            }
            .sheet(isPresented: $showEditProfile) {
                if let currentUser = viewModel.currentUser {
                    EditProfileView(user: currentUser)
                }
            }
            .padding(.horizontal)
        }
    }
}
#Preview {
    CurrentUserProfileView()
}
