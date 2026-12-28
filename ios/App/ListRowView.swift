import PSNProfileKit
import SwiftUI

struct ListRowView: View {
    let row: ListRow
    let images: ImageStore

    var body: some View {
        HStack(spacing: 16) {
            CachedImage(url: row.imageURL, images: images)
                .frame(width: 80, height: 60)

            VStack(alignment: .leading, spacing: 4) {
                Text(row.title)
                    .font(.subheadline.weight(.semibold))
                if let secondary = row.secondary {
                    Text(secondary)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                Text(row.description)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Text(row.trailingText)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }
}
