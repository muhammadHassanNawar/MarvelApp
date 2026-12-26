struct CatalogItem: Identifiable, Hashable {
    let id: Int
    let category: CatalogCategory
    let title: String
    let subtitle: String?
    let summary: String?
    let picture: CatalogPicture?
    /// Who gave the artwork to the museum.
    let creditLine: String?
}
