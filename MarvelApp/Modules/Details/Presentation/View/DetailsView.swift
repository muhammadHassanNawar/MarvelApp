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
                picture
                texts
                credits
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
            // Same gradient as the screen, so text disappears under the button while scrolling.
            .background(BrandBackground())
        }
    }
}

private extension DetailsView {
    var picture: some View {
        VStack(spacing: Dimensions.Spacing.small) {
            Color.clear
                .overlay { RemoteImage(url: viewModel.picture?.large, symbol: viewModel.category.symbol) }
                .aspectRatio(1, contentMode: .fit)
                .frame(maxWidth: Dimensions.Details.imageMaxWidth)
                .clipShape(RoundedRectangle(cornerRadius: Dimensions.Radius.medium))
                .shadow(color: .black.opacity(0.25), radius: 12, y: 6)
                .accessibilityElement()
                .accessibilityLabel(viewModel.picture?.description ?? "")
                .accessibilityHidden(viewModel.picture?.description == nil)

            if let note = viewModel.missingPictureNote {
                Text(note)
                    .font(.caption)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
            }
        }
    }

    var texts: some View {
        VStack(spacing: Dimensions.Spacing.compact) {
            Text(viewModel.title)
                .font(.title.bold())
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("details.title")
            if let subtitle = viewModel.subtitle {
                Text(subtitle).font(.headline)
            }
            Text(viewModel.summary)
                .font(.body)
                .multilineTextAlignment(.leading)
        }
        .foregroundColor(.white)
        .multilineTextAlignment(.center)
    }

    var credits: some View {
        VStack(alignment: .leading, spacing: Dimensions.Spacing.tiny) {
            ForEach(viewModel.credits, id: \.self) { credit in
                // LocalizedStringKey turns the Markdown links into tappable ones.
                Text(LocalizedStringKey(credit))
            }
        }
        .font(.caption)
        .foregroundColor(.white)
        .tint(.white)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityIdentifier("details.credits")
    }
}
