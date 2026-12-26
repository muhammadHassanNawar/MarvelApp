import Foundation

/// Builds requests for the Art Institute of Chicago API. Documentation: https://api.artic.edu/docs
struct MuseumRequestBuilder {
    private let api: APIConfiguration

    init(api: APIConfiguration) {
        self.api = api
    }

    func search(_ category: CatalogCategory, text: String?, page: Int, limit: Int) -> URLRequest? {
        var items = category.filterItems(isSearching: text != nil)
        if let text { items += category.textItems(for: text) }
        return request(path: "\(category.resource)/search", items: items, category: category, page: page, limit: limit)
    }

    func list(_ category: CatalogCategory, page: Int, limit: Int) -> URLRequest? {
        request(path: category.resource, items: [], category: category, page: page, limit: limit)
    }
}

private extension MuseumRequestBuilder {
    func request(path: String, items: [URLQueryItem], category: CatalogCategory, page: Int, limit: Int) -> URLRequest? {
        let url = api.baseURL.appendingPathComponent(path)
        guard var components = URLComponents(url: url, resolvingAgainstBaseURL: false) else { return nil }
        components.queryItems = items + [
            URLQueryItem(name: "page", value: String(page)),
            URLQueryItem(name: "limit", value: String(limit)),
            URLQueryItem(name: "fields", value: category.fields.joined(separator: ","))
        ]
        // URLComponents leaves "+" as is, and servers read it as a space.
        components.percentEncodedQuery = components.percentEncodedQuery?.replacingOccurrences(of: "+", with: "%2B")
        guard let address = components.url else { return nil }

        var request = URLRequest(url: address, timeoutInterval: 30)
        request.setValue(api.userAgent, forHTTPHeaderField: APIConfiguration.userAgentHeader)
        return request
    }
}

private extension CatalogCategory {
    var resource: String {
        switch self {
        case .artworks: return "artworks"
        case .artists: return "agents"
        case .exhibitions: return "exhibitions"
        case .galleries: return "galleries"
        case .places: return "places"
        }
    }

    var fields: [String] {
        switch self {
        case .artworks:
            return [
                "id", "title", "description", "artist_title", "date_display",
                "credit_line", "image_id", "is_public_domain", "thumbnail"
            ]
        case .artists:
            return ["id", "title", "description", "is_artist", "birth_date", "death_date"]
        case .exhibitions:
            return ["id", "title", "short_description", "aic_start_at", "aic_end_at"]
        case .galleries:
            return ["id", "title", "floor", "is_closed"]
        case .places:
            return ["id", "title"]
        }
    }

    var searchedFields: [String] {
        switch self {
        case .artworks: return ["title", "artist_title", "medium_display"]
        case .exhibitions: return ["title", "short_description"]
        case .artists, .galleries, .places: return ["title"]
        }
    }

    func filterItems(isSearching: Bool) -> [URLQueryItem] {
        switch self {
        case .artworks where !isSearching:
            // Browsing shows only artworks that have a picture we may use. Searching finds all of them.
            return [URLQueryItem(name: "query[bool][filter][0][term][is_public_domain]", value: "true")]
        case .artists:
            return [URLQueryItem(name: "query[bool][filter][0][term][is_artist]", value: "true")]
        case .exhibitions where !isSearching:
            return [URLQueryItem(name: "sort[aic_start_at][order]", value: "desc")]
        case .artworks, .exhibitions, .galleries, .places:
            return []
        }
    }

    /// The simple `q` parameter only changes the order: next to a filter it returns every item, even for a
    /// word that doesn't exist. This longer form returns only the items that match every word.
    func textItems(for text: String) -> [URLQueryItem] {
        let clause = "query[bool][must][0][multi_match]"
        return [
            URLQueryItem(name: "\(clause)[query]", value: text),
            URLQueryItem(name: "\(clause)[operator]", value: "and"),
            URLQueryItem(name: "\(clause)[type]", value: "cross_fields")
        ] + searchedFields.map { URLQueryItem(name: "\(clause)[fields][]", value: $0) }
    }
}
