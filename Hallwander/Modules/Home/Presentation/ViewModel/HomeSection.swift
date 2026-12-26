struct HomeSection: Identifiable, Equatable {
    enum State: Equatable {
        case loading
        case loaded([CatalogItem])
        case failed(message: String)
    }

    let category: CatalogCategory
    var state: State

    var id: CatalogCategory { category }
}
