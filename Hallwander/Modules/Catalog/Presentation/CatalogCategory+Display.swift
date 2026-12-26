import SwiftUI

extension CatalogCategory {
    var title: String {
        switch self {
        case .artworks: return Strings.Category.artworks
        case .artists: return Strings.Category.artists
        case .exhibitions: return Strings.Category.exhibitions
        case .galleries: return Strings.Category.galleries
        case .places: return Strings.Category.places
        }
    }

    /// Shown where there is no picture, or none we may use.
    var symbol: Image {
        switch self {
        case .artworks: return Image(systemName: "photo.artframe")
        case .artists: return Image(systemName: "person")
        case .exhibitions: return Image(systemName: "calendar")
        case .galleries: return Image(systemName: "building.columns")
        case .places: return Image(systemName: "mappin.and.ellipse")
        }
    }
}
