import SwiftUI

extension Color {
    enum Brand {
        static let start = Color("gradient_01_start")
        static let end = Color("gradient_01_end")
    }

    enum Text {
        static let primary = Color("text_01")
        static let secondary = Color("text_02")
    }

    static let shadow = Color("shadow_color")
}

extension LinearGradient {
    static let brand = LinearGradient(colors: [.Brand.start, .Brand.end], startPoint: .leading, endPoint: .trailing)
    static let placeholder = LinearGradient(
        colors: [Color("gradient_02_start"), Color("gradient_02_end")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}
