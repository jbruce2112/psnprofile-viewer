import PSNProfileKit
import SwiftUI

struct TrophyListView: View {
    private let images: ImageStore
    @State private var model: TrophyListModel

    init(gameId: String, dependencies: Dependencies) {
        images = dependencies.images
        _model = State(initialValue: TrophyListModel(gameId: gameId, repository: dependencies.repository))
    }

    var body: some View {
        Group {
            switch model.state {
            case .loading:
                ProgressView()
            case .failed(let message):
                Text(message)
                    .multilineTextAlignment(.center)
                    .padding()
            case .trophies(let rows):
                List(rows) { row in
                    ListRowView(row: row, images: images)
                        .listRowBackground(row.highlighted ? Color("Highlight") : Color.clear)
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("Trophies")
        .navigationBarTitleDisplayMode(.inline)
        .task { await model.load() }
    }
}
