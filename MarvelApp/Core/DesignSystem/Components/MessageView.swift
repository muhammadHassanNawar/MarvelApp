import SwiftUI

/// Empty and error message with an optional action.
struct MessageView: View {
    let message: String
    var actionTitle: String?
    var color: Color = .white
    var action: () -> Void = {}

    var body: some View {
        VStack(spacing: Dimensions.Spacing.small) {
            Text(message)
                .font(.subheadline)
                .multilineTextAlignment(.center)
            if let actionTitle {
                Button(actionTitle, action: action)
                    .font(.subheadline.bold())
                    .frame(minHeight: Dimensions.minimumTapSize)
            }
        }
        .foregroundColor(color)
        .padding(.horizontal, Dimensions.Spacing.large)
    }
}
