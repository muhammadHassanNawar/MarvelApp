import SwiftUI

/// Full-screen brand gradient, darkened so white text stays readable on it.
struct BrandBackground: View {
    var body: some View {
        LinearGradient.brand
            .overlay(Color.black.opacity(0.4))
            .ignoresSafeArea()
    }
}
