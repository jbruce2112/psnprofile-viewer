import PSNProfileKit
import SwiftUI

struct CachedImage: View {
    let url: URL
    let images: ImageStore
    @State private var image: UIImage?

    var body: some View {
        ZStack {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
            } else {
                Color.clear
            }
        }
        .task(id: url) {
            image = (try? await images.data(for: url)).flatMap(UIImage.init(data:))
        }
    }
}
