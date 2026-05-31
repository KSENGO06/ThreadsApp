import SwiftUI

struct ExploreView: View {
    @StateObject var viewModel = ExploreViewModel()
    @State private var searchText  = ""
    @State private var sortOption: SortOption = .username
    
    enum SortOption: String, CaseIterable {
        case username = "Name"
        case followers = "Followers"
    }
    private var filteredUsers: [User] {
        let base = searchText.isEmpty ? viewModel.users :
        viewModel.users.filter {
            $0.username.lowercased().contains(searchText.lowercased()) ||
            $0.fullname.lowercased().contains(searchText.lowercased())
        }
        switch sortOption {
        case .username:
            return base.sorted { $0.username < $1.username}
        case .followers:
            return base.sorted { ($0.followersCount ?? 0) > ($1.followersCount ?? 0)}
        }
    }
    var body: some View {
        NavigationStack {
            ScrollView {
                Picker("Sort", selection: $sortOption) {
                    ForEach(SortOption.allCases, id: \.self) {
                        Text($0.rawValue).tag($0)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.top, 8)
                LazyVStack {
                    ForEach (filteredUsers) { user in
                    NavigationLink(value: user) {
                        VStack {
                                UserCell(user: user)
                                Divider()
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
            .navigationDestination(for: User.self, destination: { user in
                ProfileView(user: user)
            })
            .navigationTitle("Search")
            .searchable(text: $searchText, prompt: "Search")
        }
    }
}

#Preview {
    ExploreView()
}
