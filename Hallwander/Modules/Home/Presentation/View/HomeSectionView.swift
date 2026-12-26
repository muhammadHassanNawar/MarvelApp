import SwiftUI

struct HomeSectionView: View {
    let section: HomeSection
    let onSeeAll: () -> Void
    let onRetry: () -> Void
    let onSelect: (CatalogItem) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Dimensions.Spacing.small) {
            header

            switch section.state {
            case .loading:
                ProgressView()
                    .tint(.white)
                    .frame(maxWidth: .infinity, minHeight: Dimensions.Card.rowMinHeight)
            case .failed(let message):
                MessageView(message: message, actionTitle: Strings.General.retry, action: onRetry)
                    .frame(maxWidth: .infinity, minHeight: Dimensions.Card.rowMinHeight)
            case .loaded(let items) where items.isEmpty:
                MessageView(message: Strings.General.noItems)
                    .frame(maxWidth: .infinity, minHeight: Dimensions.Card.rowMinHeight)
            case .loaded(let items):
                itemsRow(items)
            }
        }
    }
}

private extension HomeSectionView {
    var header: some View {
        HStack {
            Text(section.category.title)
                .font(.title3.bold())
                .accessibilityAddTraits(.isHeader)
            Spacer()
            Button(Strings.Home.seeAll, action: onSeeAll)
                .font(.subheadline.weight(.semibold))
                .frame(minHeight: Dimensions.minimumTapSize)
                .accessibilityLabel("\(Strings.Home.seeAll) \(section.category.title)")
                .accessibilityIdentifier("home.seeAll.\(section.category.rawValue)")
        }
        .foregroundColor(.white)
        .padding(.horizontal, Dimensions.Spacing.medium)
    }

    func itemsRow(_ items: [CatalogItem]) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: Dimensions.Spacing.compact) {
                ForEach(items) { item in
                    Button { onSelect(item) } label: { card(for: item) }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("home.item.\(item.category.rawValue).\(item.id)")
                }
            }
            .padding(.horizontal, Dimensions.Spacing.medium)
        }
    }

    @ViewBuilder
    func card(for item: CatalogItem) -> some View {
        switch section.category {
        case .artworks: CatalogCardView(item: item, size: Dimensions.Card.poster)
        case .artists: ArtistBadgeView(item: item)
        case .exhibitions: CatalogCardView(item: item, size: Dimensions.Card.standard)
        case .galleries, .places: CatalogCardView(item: item, size: Dimensions.Card.wide)
        }
    }
}
