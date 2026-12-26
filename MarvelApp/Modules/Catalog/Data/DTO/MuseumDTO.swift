import Foundation

struct MuseumResponseDTO: Decodable {
    struct Pagination: Decodable {
        let total: Int
        let totalPages: Int
    }

    struct Config: Decodable {
        let iiifUrl: URL
    }

    let pagination: Pagination
    let data: [MuseumItemDTO]
    let config: Config
}

/// Fields of every type. Each type fills only its own, and any of them can be missing.
struct MuseumItemDTO: Decodable {
    struct Thumbnail: Decodable {
        let altText: String?
    }

    let id: Int?
    let title: String?
    let description: String?

    // Artworks
    let artistTitle: String?
    let dateDisplay: String?
    let creditLine: String?
    let imageId: String?
    @FalseIfMissing var isPublicDomain: Bool
    let thumbnail: Thumbnail?

    // Artists
    @FalseIfMissing var isArtist: Bool
    let birthDate: Int?
    let deathDate: Int?

    // Exhibitions
    let shortDescription: String?
    let aicStartAt: String?
    let aicEndAt: String?

    // Galleries
    let floor: String?
    @FalseIfMissing var isClosed: Bool
}

/// Reads a missing or null flag as `false`, so nothing counts as public domain or as an artist by accident.
@propertyWrapper
struct FalseIfMissing: Decodable {
    let wrappedValue: Bool

    init(wrappedValue: Bool) {
        self.wrappedValue = wrappedValue
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        wrappedValue = container.decodeNil() ? false : try container.decode(Bool.self)
    }
}

extension KeyedDecodingContainer {
    func decode(_ type: FalseIfMissing.Type, forKey key: Key) throws -> FalseIfMissing {
        try decodeIfPresent(type, forKey: key) ?? FalseIfMissing(wrappedValue: false)
    }
}

// MARK: - Mapping to domain
extension MuseumItemDTO {
    /// `nil` when the item has no identity or nothing to show, or is an organisation instead of an artist.
    func domain(category: CatalogCategory, imageServer: URL) -> CatalogItem? {
        guard let id, let title = title?.nonBlank else { return nil }
        if category == .artists && !isArtist { return nil }
        return CatalogItem(
            id: id,
            category: category,
            title: title,
            subtitle: subtitle(for: category),
            summary: (description ?? shortDescription)?.plainText.nonBlank,
            picture: category == .artworks ? picture(imageServer: imageServer) : nil,
            creditLine: creditLine?.nonBlank
        )
    }

    private func picture(imageServer: URL) -> CatalogPicture? {
        guard isPublicDomain, let imageId = imageId?.nonBlank else { return nil }
        func url(width: Int) -> URL {
            imageServer.appendingPathComponent("\(imageId)/full/\(width),/0/default.jpg")
        }
        // Sizes the museum recommends, because its servers already hold them.
        return CatalogPicture(thumbnail: url(width: 400), large: url(width: 843), description: thumbnail?.altText?.nonBlank)
    }

    private func subtitle(for category: CatalogCategory) -> String? {
        switch category {
        case .artworks:
            return [artistTitle?.nonBlank, dateDisplay?.nonBlank].compactMap { $0 }.joined(separator: ", ").nonBlank
        case .artists:
            return Self.range(birthDate.map(String.init), deathDate.map(String.init))
        case .exhibitions:
            return Self.range(aicStartAt.map { String($0.prefix(4)) }, aicEndAt.map { String($0.prefix(4)) })
        case .galleries:
            return [floor?.nonBlank.map(Strings.Gallery.floor), isClosed ? Strings.Gallery.closed : nil]
                .compactMap { $0 }.joined(separator: ", ").nonBlank
        case .places:
            return nil
        }
    }

    private static func range(_ start: String?, _ end: String?) -> String? {
        guard let start else { return nil }
        guard let end else { return "\(start)–" }
        return start == end ? start : "\(start)–\(end)"
    }
}

private extension String {
    var nonBlank: String? {
        let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    /// The museum sends HTML. Keeps the paragraphs and drops the tags.
    var plainText: String {
        let entities = ["&nbsp;": " ", "&quot;": "\"", "&#39;": "'", "&lt;": "<", "&gt;": ">", "&amp;": "&"]
        var text = replacingOccurrences(of: "\n", with: " ")
            .replacingOccurrences(of: "</p>|<br ?/?>", with: "\n\n", options: .regularExpression)
            .replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
        // "&amp;" goes last, so "&amp;lt;" stays the text "&lt;".
        for entity in entities.keys.sorted(by: { $1 == "&amp;" && $0 != "&amp;" }) {
            text = text.replacingOccurrences(of: entity, with: entities[entity] ?? "")
        }
        return text
            .replacingOccurrences(of: "\\s*\\n\\s*", with: "\n\n", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
