import Foundation
import PSNProfileKit

struct Dependencies {
    let repository: ProfileRepository
    let images: ImageStore
    var initialTab: AppTab = .games
    var initialGameId: String?

    static func make() -> Dependencies {
        #if DEBUG
        if let demo = demo() { return demo }
        #endif
        return Dependencies(
            repository: ProfileRepository(
                provider: makeDataProvider(),
                store: ProfileStore(fileURL: ProfileStore.defaultFileURL())
            ),
            images: ImageStore()
        )
    }

    #if DEBUG
    /// Opens a given screen, for screenshots and UI checks:
    /// `-demoScreen games|trophies|profile|account [-demoStore <saved profile.json>]`
    ///
    /// Never uses a data provider, and works on a copy, so real data isn't touched.
    private static func demo() -> Dependencies? {
        let arguments = UserDefaults.standard
        guard let screen = arguments.string(forKey: "demoScreen") else { return nil }

        let file = FileManager.default.temporaryDirectory
            .appendingPathComponent("\(UUID().uuidString).json")
        if let saved = arguments.string(forKey: "demoStore") {
            try? FileManager.default.copyItem(at: URL(fileURLWithPath: saved), to: file)
        }

        var dependencies = Dependencies(
            repository: ProfileRepository(provider: nil, store: ProfileStore(fileURL: file)),
            images: ImageStore()
        )
        switch screen {
        case "profile": dependencies.initialTab = .profile
        case "account": dependencies.initialTab = .account
        case "trophies": dependencies.initialGameId = "game-1"
        default: break
        }
        return dependencies
    }
    #endif
}
