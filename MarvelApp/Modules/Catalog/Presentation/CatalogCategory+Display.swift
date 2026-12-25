import Foundation

extension CatalogCategory {
    var title: String {
        switch self {
        case .characters: return Strings.Category.characters
        case .comics: return Strings.Category.comics
        case .events: return Strings.Category.events
        case .series: return Strings.Category.series
        case .stories: return Strings.Category.stories
        }
    }
}
