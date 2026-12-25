import Foundation

/// A value type, because the screen shows one item that never changes.
struct DetailsViewModel {
    private let item: CatalogItem

    var title: String { item.title }
    var imageURL: URL? { item.imageURL }
    var summary: String { item.summary ?? Strings.Details.noDescription }

    init(item: CatalogItem) {
        self.item = item
    }
}
