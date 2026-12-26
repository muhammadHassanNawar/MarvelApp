import Foundation

/// A picture the app is allowed to show: only artworks marked as public domain have one.
struct CatalogPicture: Hashable {
    let thumbnail: URL
    let large: URL
    /// Written by the museum, for VoiceOver.
    let description: String?
}
