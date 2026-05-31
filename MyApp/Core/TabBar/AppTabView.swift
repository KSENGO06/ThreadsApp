import SwiftUI

struct AppTabView: View {
    
    @State private var selectedTab = 0
    @State private var showUploadThreadView = false
    var body: some View {
        TabView(selection: $selectedTab) {
            FeedView()
                .tabItem {
                    Image(systemName: selectedTab == 0 ? "house.fill" : "house")
                        .environment(\.symbolVariants, selectedTab == 0 ? .fill : .none)
                }
                .tag(0)
                .onAppear { selectedTab = 0 }
            
            ExploreView()
                .tabItem {
                    Image(systemName: "magnifyingglass")
                }
                .tag(1)
                .onAppear { selectedTab = 1 }
            
            UploadThredView()
                .tabItem {
                    Image(systemName: "plus")
                }
                .tag(2)
                .onAppear { selectedTab = 2 }
            
            ActivityView()
                .tabItem {
                    Image(systemName: selectedTab == 3 ? "heart.fill" : "heart")
                        .environment(\.symbolVariants, selectedTab == 3 ? .fill : .none)
                }
                .tag(3)
                .onAppear { selectedTab = 3 }
            
            CurrentUserProfileView()
                .tabItem {
                    Image(systemName: selectedTab == 4 ? "person.fill" : "person")
                        .environment(\.symbolVariants, selectedTab == 4 ? .fill : .none)
                }
                .tag(4)
                .onAppear { selectedTab = 4 }
        }
        .onChange(of: selectedTab, { oldValue, newValue in
            showUploadThreadView = selectedTab == 2
        })
        .sheet(isPresented:$showUploadThreadView) {
            selectedTab = 0
        } content: {
            UploadThredView()
        }
        .tint(.black)
    }
}
