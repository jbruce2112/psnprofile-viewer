import PSNProfileKit
import SwiftUI

struct ProfileView: View {
    private let images: ImageStore
    @State private var model: ProfileModel

    init(dependencies: Dependencies) {
        images = dependencies.images
        _model = State(initialValue: ProfileModel(repository: dependencies.repository))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                if let summary = model.summary {
                    VStack(spacing: 8) {
                        CachedImage(url: summary.imageURL, images: images)
                            .frame(width: 80, height: 80)
                        Text(summary.heading)
                            .font(.title2)
                        Text(summary.subheading)
                            .font(.subheadline)
                            .multilineTextAlignment(.center)
                        ForEach(summary.stats) { stat in
                            VStack(spacing: 4) {
                                Text(stat.value)
                                    .font(.title3)
                                Text(stat.label)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.top, 8)
                            .accessibilityElement(children: .combine)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                } else if let message = model.errorMessage {
                    Text(message)
                        .multilineTextAlignment(.center)
                        .padding()
                }
            }
            .navigationTitle("Profile")
            .task { await model.load() }
        }
    }
}
