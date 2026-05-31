import SwiftUI

struct ContentView: View {
    @StateObject var viewModel = ContentViewModel()
    var body: some View {
        Group {
            if viewModel.userSession != nil {
                AppTabView()
            } else {
                LoginView()
            }
        }
    }
}
#Preview {
    ContentView()
}
