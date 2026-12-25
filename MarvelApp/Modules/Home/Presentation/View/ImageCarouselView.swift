import SwiftUI

struct ImageCarouselView: View {
    let images: [SlideshowImage]

    var body: some View {
        TabView {
            ForEach(images) { item in
                // The clear base keeps the wide photo from stretching the page.
                Color.clear
                    .overlay { item.image.resizable().scaledToFill() }
                    .clipShape(RoundedRectangle(cornerRadius: Dimensions.Radius.medium))
                    .padding(.horizontal, Dimensions.Spacing.medium)
                    .padding(.bottom, Dimensions.Home.carouselIndicatorHeight)
            }
        }
        .tabViewStyle(.page)
        .frame(height: Dimensions.Home.carouselHeight + Dimensions.Home.carouselIndicatorHeight)
        .accessibilityHidden(true)
    }
}
