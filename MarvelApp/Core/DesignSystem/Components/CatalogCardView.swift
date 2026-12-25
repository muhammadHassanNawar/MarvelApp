import SwiftUI

/// Image card with its text over a dark gradient, so it stays readable on any artwork.
struct CatalogCardView: View {
    private let item: CatalogItem
    private let width: CGFloat?
    private let height: CGFloat
    private let showsSummary: Bool

    /// Fixed size, for horizontal rows.
    init(item: CatalogItem, size: CGSize, showsSummary: Bool = false) {
        self.item = item
        self.width = size.width
        self.height = size.height
        self.showsSummary = showsSummary
    }

    /// Fills the available width, for grids.
    init(item: CatalogItem, height: CGFloat, showsSummary: Bool = false) {
        self.item = item
        self.width = nil
        self.height = height
        self.showsSummary = showsSummary
    }

    var body: some View {
        Color.clear
            .frame(width: width, height: height)
            .frame(maxWidth: width == nil ? .infinity : nil)
            // Aligned to the top, where the faces are in portrait artwork.
            .overlay(alignment: .top) { RemoteImage(url: item.imageURL) }
            .overlay {
                LinearGradient(colors: [.clear, .black.opacity(0.85)], startPoint: .center, endPoint: .bottom)
            }
            .overlay(alignment: .bottomLeading) { texts }
            .clipShape(RoundedRectangle(cornerRadius: Dimensions.Radius.medium))
            .contentShape(RoundedRectangle(cornerRadius: Dimensions.Radius.medium))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(item.title)
    }

    private var texts: some View {
        VStack(alignment: .leading, spacing: Dimensions.Spacing.tiny) {
            Text(item.title)
                .font(.subheadline.bold())
                .lineLimit(2)
            if showsSummary, let summary = item.summary {
                Text(summary)
                    .font(.caption)
                    .lineLimit(2)
            }
        }
        .multilineTextAlignment(.leading)
        .foregroundColor(.white)
        .padding(Dimensions.Spacing.compact)
    }
}
