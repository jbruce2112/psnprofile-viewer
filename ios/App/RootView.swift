import PSNProfileKit
import SwiftUI

enum AppTab: Hashable {
    case games, profile, account
}

/// The Android app's navigation drawer, as a tab bar.
struct RootView: View {
    let dependencies: Dependencies
    @State private var tab: AppTab

    init(dependencies: Dependencies) {
        self.dependencies = dependencies
        _tab = State(initialValue: dependencies.initialTab)
    }

    var body: some View {
        TabView(selection: $tab) {
            GameListView(dependencies: dependencies)
                .tabItem { Label("Games", systemImage: "gamecontroller") }
                .tag(AppTab.games)
            ProfileView(dependencies: dependencies)
                .tabItem { Label("Profile", systemImage: "person.crop.circle") }
                .tag(AppTab.profile)
            SwitchAccountView(repository: dependencies.repository) { tab = .games }
                .tabItem { Label("Account", systemImage: "arrow.left.arrow.right") }
                .tag(AppTab.account)
        }
    }
}
