import SwiftUI

/// Image card with its text over a dark gradient, so it stays readable on any artwork.
struct CatalogCardView: View {
    private let item: CatalogItem
    private let width: CGFloat?
    private let height: CGFloat

    /// Fixed size, for horizontal rows.
    init(item: CatalogItem, size: CGSize) {
        self.item = item
        self.width = size.width
        self.height = size.height
    }

    /// Fills the available width, for grids.
    init(item: CatalogItem, height: CGFloat) {
        self.item = item
        self.width = nil
        self.height = height
    }

    var body: some View {
        Color.clear
            .frame(width: width, height: height)
            .frame(maxWidth: width == nil ? .infinity : nil)
            .overlay { RemoteImage(url: item.picture?.thumbnail, symbol: item.category.symbol, symbolAlignment: .top) }
            .overlay {
                LinearGradient(colors: [.clear, .black.opacity(0.85)], startPoint: .center, endPoint: .bottom)
            }
            .overlay(alignment: .bottomLeading) { texts }
            .clipShape(RoundedRectangle(cornerRadius: Dimensions.Radius.medium))
            .contentShape(RoundedRectangle(cornerRadius: Dimensions.Radius.medium))
            .accessibilityElement(children: .combine)
    }

    private var texts: some View {
        VStack(alignment: .leading, spacing: Dimensions.Spacing.tiny) {
            Text(item.title)
                .font(.subheadline.bold())
                .lineLimit(2)
            if let subtitle = item.subtitle {
                Text(subtitle)
                    .font(.caption)
                    .lineLimit(2)
            }
        }
        .multilineTextAlignment(.leading)
        .foregroundColor(.white)
        .padding(Dimensions.Spacing.compact)
    }
}
