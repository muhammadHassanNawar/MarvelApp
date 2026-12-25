import Foundation

enum CatalogCategory: String, CaseIterable, Identifiable, Hashable {
    case characters, comics, events, series, stories

    var id: Self { self }
}
