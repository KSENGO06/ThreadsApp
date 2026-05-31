import SwiftUI
struct UserContentListView: View {
    @StateObject var viewModel: UserContentlistViewModel
    @Binding var path: NavigationPath
    @State private var selectedFilter: ProfileThreadFilter = .threads
    @State private var replies = [Reply]()
    @Namespace var animation
    
    private var filterBarWidth: CGFloat {
        UIScreen.main.bounds.width / CGFloat(ProfileThreadFilter.allCases.count) - 16
    }
    init(user: User, path: Binding<NavigationPath>) {
        self._viewModel = StateObject(wrappedValue: UserContentlistViewModel(user: user))
        self._path = path
    }
    
    var body: some View {
        VStack {
            HStack {
                ForEach(ProfileThreadFilter.allCases) { filter in
                    VStack {
                        Text(filter.title).font(.subheadline)
                            .fontWeight(selectedFilter == filter ? .semibold : .regular)
                        if selectedFilter == filter {
                            Rectangle().foregroundStyle(.black)
                                .frame(width: 180, height: 1)
                                .matchedGeometryEffect(id: "item", in: animation)
                        } else {
                            Rectangle().foregroundStyle(.clear)
                                .frame(width: filterBarWidth, height: 1)
                        }
                    }
                    .onTapGesture {
                        withAnimation(.spring()) { selectedFilter = filter }
                    }
                }
            }
            LazyVStack {
                switch selectedFilter {
                case .threads:
                    ForEach(viewModel.threads) { thread in
                        ThredCell(thread: thread)
                            .onTapGesture { path.append(thread) }
                    }
                case .replise:
                    ForEach(replies) { reply in
                        ReplyCell(reply: reply)
                    }
                }
            }
        }
        .padding(.vertical, 8)
        .task {
            do {
                replies = try await ReplyService.fetchUserReplies(uid: viewModel.user.id)
            } catch {
                print("DEBUG: \(error)")
            }
        }
    }
}
