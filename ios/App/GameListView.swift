import PSNProfileKit
import SwiftUI

struct GameListView: View {
    private let dependencies: Dependencies
    @State private var model: GameListModel
    @State private var path: [String]

    init(dependencies: Dependencies) {
        self.dependencies = dependencies
        _model = State(initialValue: GameListModel(repository: dependencies.repository))
        _path = State(initialValue: dependencies.initialGameId.map { [$0] } ?? [])
    }

    var body: some View {
        NavigationStack(path: $path) {
            content
                .navigationTitle("Games")
                .navigationDestination(for: String.self) { gameId in
                    TrophyListView(gameId: gameId, dependencies: dependencies)
                }
                .task { await model.load() }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch model.state {
        case .loading:
            ProgressView()
        case .empty(let message):
            Text(message)
                .multilineTextAlignment(.center)
                .padding()
        case .games(let rows):
            List(rows) { row in
                NavigationLink(value: row.id) {
                    ListRowView(row: row, images: dependencies.images)
                }
                .listRowBackground(row.highlighted ? Color("Highlight") : Color.clear)
            }
            .listStyle(.plain)
        }
    }
}
