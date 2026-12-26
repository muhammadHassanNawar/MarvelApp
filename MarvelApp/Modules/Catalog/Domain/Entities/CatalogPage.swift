struct CatalogPage: Equatable {
    let items: [CatalogItem]
    /// Offset to request the next page with, or `nil` on the last page.
    let nextOffset: Int?
    /// `true` when more results exist but the museum doesn't let anyone read further.
    let reachedLimit: Bool
}
