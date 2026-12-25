import Foundation

struct CatalogItem: Identifiable, Hashable {
    let id: Int
    let title: String
    let summary: String?
    let imageURL: URL?
}
