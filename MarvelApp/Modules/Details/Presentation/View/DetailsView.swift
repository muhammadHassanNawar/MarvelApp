import SwiftUI

struct DetailsView: View {
    @EnvironmentObject private var router: AppRouter
    private let viewModel: DetailsViewModel

    init(viewModel: DetailsViewModel) {
        self.viewModel = viewModel
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Dimensions.Spacing.large) {
                Color.clear
                    .overlay { RemoteImage(url: viewModel.imageURL) }
                    .aspectRatio(Dimensions.Details.imageRatio, contentMode: .fit)
                    .frame(maxWidth: Dimensions.Details.imageMaxWidth)
                    .clipShape(RoundedRectangle(cornerRadius: Dimensions.Radius.medium))
                    .shadow(color: .black.opacity(0.25), radius: 12, y: 6)
                    .accessibilityHidden(true)

                VStack(spacing: Dimensions.Spacing.compact) {
                    Text(viewModel.title)
                        .font(.title.bold())
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityIdentifier("details.title")
                    Text(viewModel.summary)
                        .font(.body)
                }
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(Dimensions.Spacing.large)
        }
        .background(BrandBackground())
        .safeAreaInset(edge: .top, spacing: 0) {
            HStack {
                IconButton(image: .Icon.close, label: Strings.General.close, action: router.dismissDetails)
                    .accessibilityIdentifier("details.close")
                Spacer()
            }
            .foregroundColor(.white)
            .padding(.horizontal, Dimensions.Spacing.small)
        }
    }
}
