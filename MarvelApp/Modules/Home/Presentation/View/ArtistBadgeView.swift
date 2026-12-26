import SwiftUI

struct ArtistBadgeView: View {
    let item: CatalogItem

    var body: some View {
        VStack(spacing: Dimensions.Spacing.small) {
            RemoteImage(url: item.picture?.thumbnail, symbol: item.category.symbol)
                .frame(width: Dimensions.Card.badgeSize, height: Dimensions.Card.badgeSize)
                .clipShape(Circle())
                .overlay { Circle().strokeBorder(.white, lineWidth: 3) }

            Text(item.title)
                .font(.caption.weight(.semibold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .lineLimit(2, reservesSpace: true)
        }
        .frame(width: Dimensions.Card.badgeSize + Dimensions.Spacing.medium)
        .accessibilityElement(children: .combine)
    }
}
