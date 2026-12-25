import Foundation

struct CatalogPage: Equatable {
    let items: [CatalogItem]
    /// Offset to request the next page with, or `nil` on the last page.
    let nextOffset: Int?
}
