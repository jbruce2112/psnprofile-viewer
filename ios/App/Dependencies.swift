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
                service: ScrapingProfileService(),
                store: ProfileStore(fileURL: ProfileStore.defaultFileURL())
            ),
            images: ImageStore()
        )
    }

    #if DEBUG
    /// Runs the app on saved pages instead of the live site, for screenshots and UI checks:
    /// `-demoFixtures <folder> -demoScreen games|trophies|profile|account`
    private static func demo() -> Dependencies? {
        let arguments = UserDefaults.standard
        guard let folder = arguments.string(forKey: "demoFixtures") else { return nil }

        // A throwaway store, so the demo never touches real data.
        let file = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("profile.json")
        let contents = #"{"currentUser":"jbruce2112","accounts":{}}"#
        try? FileManager.default.createDirectory(
            at: file.deletingLastPathComponent(), withIntermediateDirectories: true
        )
        try? Data(contents.utf8).write(to: file)

        var dependencies = Dependencies(
            repository: ProfileRepository(
                service: ScrapingProfileService(fetcher: SavedPages(folder: URL(fileURLWithPath: folder))),
                store: ProfileStore(fileURL: file)
            ),
            images: ImageStore()
        )
        switch arguments.string(forKey: "demoScreen") {
        case "profile": dependencies.initialTab = .profile
        case "account": dependencies.initialTab = .account
        case "trophies": dependencies.initialGameId = "5879-horizon-zero-dawn"
        default: break
        }
        return dependencies
    }
    #endif
}

#if DEBUG
private struct SavedPages: PageFetching {
    let folder: URL

    func page(_ pathComponents: [String]) async throws -> String {
        let name = pathComponents.first == "trophies" ? "trophylist-zerodawn.html" : "gamelist.html"
        return try String(contentsOf: folder.appendingPathComponent(name), encoding: .utf8)
    }
}
#endif
