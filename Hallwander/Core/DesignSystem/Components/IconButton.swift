import SwiftUI

struct IconButton: View {
    let image: Image
    /// Read by VoiceOver, because the button has no visible text.
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            image
                .font(.body.weight(.semibold))
                .frame(width: Dimensions.minimumTapSize, height: Dimensions.minimumTapSize)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}
