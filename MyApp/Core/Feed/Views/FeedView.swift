import SwiftUI
struct FeedView: View {
    
    @StateObject private var viewModel = FeedViewModel()
    
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                LazyVStack {
                    ForEach(viewModel.threads) { thred in
                        ThredCell(thread: thred)
                    }
                }
            }
            .refreshable {
                await viewModel.fetchThreads()
            }
            .navigationTitle("Threads")
            .navigationBarTitleDisplayMode(.inline)
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    Task{ await viewModel.fetchThreads()}
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                        .foregroundColor(Color(.black))
                }
            }
        }
    }
}

