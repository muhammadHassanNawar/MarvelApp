import SwiftUI

extension Image {
    enum Brand {
        static let logo = Image("logo_mark")
    }

    enum Icon {
        static let search = Image(systemName: "magnifyingglass")
        static let clear = Image(systemName: "xmark.circle.fill")
        static let close = Image(systemName: "xmark")
        static let expand = Image(systemName: "chevron.down")
        static let selected = Image(systemName: "checkmark")
    }
}
