import SwiftUI

/// Public domain artworks, each with its credit.
struct FeaturedCarouselView: View {
    let artworks: [CatalogItem]
    let onSelect: (CatalogItem) -> Void

    var body: some View {
        TabView {
            ForEach(artworks) { artwork in
                Button { onSelect(artwork) } label: { slide(for: artwork) }
                    .buttonStyle(.plain)
                    .padding(.horizontal, Dimensions.Spacing.medium)
                    .padding(.bottom, Dimensions.Home.carouselIndicatorHeight)
                    .accessibilityIdentifier("home.featured.\(artwork.id)")
            }
        }
        .tabViewStyle(.page)
        .frame(height: Dimensions.Home.carouselHeight + Dimensions.Home.carouselIndicatorHeight)
    }

    private func slide(for artwork: CatalogItem) -> some View {
        // The clear base keeps the wide picture from stretching the page.
        Color.clear
            .overlay { RemoteImage(url: artwork.picture?.large, symbol: artwork.category.symbol) }
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: Dimensions.Spacing.tiny) {
                    Text(artwork.title).font(.subheadline.bold())
                    if let subtitle = artwork.subtitle { Text(subtitle).font(.caption) }
                    Text(Strings.Credits.featured).font(.caption2)
                }
                .lineLimit(1)
                .foregroundColor(.white)
                .padding(Dimensions.Spacing.compact)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.black.opacity(0.6))
            }
            .clipShape(RoundedRectangle(cornerRadius: Dimensions.Radius.medium))
            .contentShape(RoundedRectangle(cornerRadius: Dimensions.Radius.medium))
            .accessibilityElement(children: .combine)
    }
}
