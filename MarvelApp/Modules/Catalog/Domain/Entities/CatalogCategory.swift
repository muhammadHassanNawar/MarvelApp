enum CatalogCategory: String, CaseIterable, Identifiable, Hashable {
    case artworks, artists, exhibitions, galleries, places

    var id: Self { self }
}
