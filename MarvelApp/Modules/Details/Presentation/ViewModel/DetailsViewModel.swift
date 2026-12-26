import Foundation

/// A value type, because the screen shows one item that never changes.
struct DetailsViewModel {
    private let item: CatalogItem

    var title: String { item.title }
    var subtitle: String? { item.subtitle }
    var summary: String { item.summary ?? Strings.Details.noDescription }
    var category: CatalogCategory { item.category }
    var picture: CatalogPicture? { item.picture }

    /// Says why there is no picture. Only artworks are expected to have one.
    var missingPictureNote: String? {
        item.category == .artworks && item.picture == nil ? Strings.Details.noPicture : nil
    }

    /// Credits the museum's terms ask for. They contain links in Markdown.
    var credits: [String] {
        switch item.category {
        case .artworks:
            return [
                item.creditLine,
                item.picture == nil ? nil : Strings.Credits.publicDomainPicture,
                item.summary == nil ? nil : Strings.Credits.artworkDescription
            ].compactMap { $0 }
        case .places:
            return [Strings.Credits.places]
        case .artists, .exhibitions, .galleries:
            return [Strings.Credits.openData]
        }
    }

    init(item: CatalogItem) {
        self.item = item
    }
}
