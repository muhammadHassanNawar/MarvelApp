import Foundation
import XCTest

/// Real answers of the museum API, saved by `LiveMuseumTests`.
enum Recording: String, CaseIterable {
    case artworksBrowse = "artworks-browse"
    case artworksSearch = "artworks-search"
    case artworksNoMatch = "artworks-no-match"
    case artistsSearch = "artists-search"
    case exhibitionsSearch = "exhibitions-search"
    case galleriesFirstPage = "galleries-1"
    case galleriesSecondPage = "galleries-2"
    case placesSearch = "places-search"
    case tooManyResults = "too-many-results"

    private final class Token {}

    func data() throws -> Data {
        let url = Bundle(for: Token.self).url(forResource: rawValue, withExtension: "json")
        return try Data(contentsOf: XCTUnwrap(url, "Missing recording \(rawValue)"))
    }
}
