import PSNProfileKit
import SwiftUI

@main
struct PSNProfileViewerApp: App {
    private let dependencies = Dependencies.make()

    var body: some Scene {
        WindowGroup {
            RootView(dependencies: dependencies)
        }
    }
}
