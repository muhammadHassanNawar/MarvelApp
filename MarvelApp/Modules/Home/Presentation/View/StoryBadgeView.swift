import SwiftUI

struct StoryBadgeView: View {
    let item: CatalogItem

    var body: some View {
        VStack(spacing: Dimensions.Spacing.small) {
            Color.clear
                .overlay(alignment: .top) { RemoteImage(url: item.imageURL) }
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
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(item.title)
    }
}
