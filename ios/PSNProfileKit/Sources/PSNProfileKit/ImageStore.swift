import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// Disk cache for covers, avatars and trophy icons, so they also show offline.
public actor ImageStore {
    private let directory: URL
    private let download: @Sendable (URL) async throws -> Data

    public init(
        directory: URL = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("images"),
        download: @escaping @Sendable (URL) async throws -> Data = ImageStore.fetch
    ) {
        self.directory = directory
        self.download = download
    }

    public static let fetch: @Sendable (URL) async throws -> Data = { url in
        let (data, response) = try await URLSession.shared.data(from: url)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        return data
    }

    public func data(for url: URL) async throws -> Data {
        let file = directory.appendingPathComponent(fileName(for: url))
        if let cached = try? Data(contentsOf: file) { return cached }

        let data = try await download(url)
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try? data.write(to: file, options: .atomic)
        return data
    }

    /// A stable FNV-1a hash of the URL; `hashValue` changes between launches.
    private func fileName(for url: URL) -> String {
        let hash = url.absoluteString.utf8.reduce(UInt64(14_695_981_039_346_656_037)) {
            ($0 ^ UInt64($1)) &* 1_099_511_628_211
        }
        return String(hash, radix: 16)
    }
}
