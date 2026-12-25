import SwiftUI

enum SlideshowImage: Int, CaseIterable, Identifiable {
    case first = 1, second, third, fourth, fifth, sixth, seventh, eighth, ninth, tenth

    var id: Self { self }
    var image: Image { Image("imageSlideshow\(rawValue)") }
}
