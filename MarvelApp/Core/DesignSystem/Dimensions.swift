import CoreGraphics

enum Dimensions {
    static let minimumTapSize: CGFloat = 44

    enum Spacing {
        static let tiny: CGFloat = 4
        static let small: CGFloat = 8
        static let compact: CGFloat = 12
        static let medium: CGFloat = 16
        static let large: CGFloat = 24
    }

    enum Radius {
        static let small: CGFloat = 12
        static let medium: CGFloat = 16
    }

    enum Card {
        static let wide = CGSize(width: 200, height: 120)
        static let poster = CGSize(width: 180, height: 260)
        static let standard = CGSize(width: 184, height: 168)
        static let badgeSize: CGFloat = 84
        static let rowMinHeight: CGFloat = 120
        static let placeholderLogoSize: CGFloat = 72
    }

    enum Home {
        static let logoSize: CGFloat = 40
        static let carouselHeight: CGFloat = 200
        static let carouselIndicatorHeight: CGFloat = 36
    }

    enum Search {
        static let fieldHeight: CGFloat = 52
        static let cardHeight: CGFloat = 240
        static let minimumColumnWidth: CGFloat = 150
    }

    enum Details {
        static let imageRatio: CGFloat = 2 / 3
        static let imageMaxWidth: CGFloat = 260
    }
}
