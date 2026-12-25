import Foundation

struct CatalogResponseDTO: Decodable {
    let data: CatalogPageDTO
}

struct CatalogPageDTO: Decodable {
    let offset: Int
    let total: Int
    let results: [CatalogItemDTO]
}

struct CatalogItemDTO: Decodable {
    let id: Int?
    let title: String?
    let name: String?
    let description: String?
    let thumbnail: CatalogThumbnailDTO?
}

struct CatalogThumbnailDTO: Decodable {
    let path: String?
    let fileExtension: String?

    private enum CodingKeys: String, CodingKey {
        case path
        case fileExtension = "extension"
    }
}

// MARK: - Mapping to domain
extension CatalogPageDTO {
    var domain: CatalogPage {
        // Counts raw results, so items dropped by the mapping don't shift the next page.
        let next = offset + results.count
        return CatalogPage(
            items: results.compactMap(\.domain),
            nextOffset: results.isEmpty || next >= total ? nil : next
        )
    }
}

extension CatalogItemDTO {
    /// `nil` when the item has no identity or nothing to show.
    var domain: CatalogItem? {
        guard let id, let title = (title ?? name)?.nonBlank else { return nil }
        return CatalogItem(id: id, title: title, summary: description?.nonBlank, imageURL: thumbnail?.url)
    }
}

private extension CatalogThumbnailDTO {
    var url: URL? {
        guard let path = path?.nonBlank,
              let fileExtension = fileExtension?.nonBlank,
              !path.hasSuffix("image_not_available"),
              var components = URLComponents(string: "\(path).\(fileExtension)")
        else { return nil }
        // The API returns http links, which App Transport Security blocks.
        if components.scheme == "http" { components.scheme = "https" }
        return components.url
    }
}

private extension String {
    var nonBlank: String? {
        let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
