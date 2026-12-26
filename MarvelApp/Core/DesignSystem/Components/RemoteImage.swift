import SDWebImage
import SDWebImageSwiftUI
import SwiftUI

/// Cached remote image that fills its container and keeps a placeholder while loading or on failure.
/// The rest of the app doesn't know which image library is behind it.
struct RemoteImage: View {
    let url: URL?
    let symbol: Image
    /// Cards move the symbol up, away from their text.
    var symbolAlignment: Alignment = .center

    /// Pictures come from the museum too, so they carry the same introduction as the API requests.
    static func setUserAgent(_ userAgent: String) {
        SDWebImageDownloader.shared.setValue(userAgent, forHTTPHeaderField: APIConfiguration.userAgentHeader)
    }

    var body: some View {
        WebImage(url: url) { image in
            image
                .resizable()
                .scaledToFill()
        } placeholder: {
            ZStack(alignment: symbolAlignment) {
                LinearGradient.placeholder
                symbol
                    .font(.largeTitle)
                    .foregroundColor(.white.opacity(0.6))
                    .padding(Dimensions.Spacing.medium)
            }
        }
        .accessibilityHidden(true)
    }
}
