import SDWebImageSwiftUI
import SwiftUI

/// Cached remote image that fills its container and keeps a placeholder while loading or on failure.
/// The rest of the app doesn't know which image library is behind it.
struct RemoteImage: View {
    let url: URL?

    var body: some View {
        WebImage(url: url) { image in
            image
                .resizable()
                .scaledToFill()
        } placeholder: {
            ZStack {
                LinearGradient.placeholder
                Image.Brand.logo
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: Dimensions.Card.placeholderLogoSize)
                    .opacity(0.5)
                    .padding(Dimensions.Spacing.small)
            }
        }
        .accessibilityHidden(true)
    }
}
