import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var router: AppRouter
    @StateObject private var viewModel: HomeViewModel

    init(viewModel: @autoclosure @escaping () -> HomeViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel())
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Dimensions.Spacing.large) {
                if !viewModel.featured.isEmpty {
                    FeaturedCarouselView(artworks: viewModel.featured, onSelect: router.openDetails)
                }

                ForEach(viewModel.sections) { section in
                    HomeSectionView(
                        section: section,
                        onSeeAll: { router.openSearch(category: section.category) },
                        onRetry: { viewModel.retry(section.category) },
                        onSelect: router.openDetails
                    )
                }
            }
            .padding(.vertical, Dimensions.Spacing.medium)
        }
        .scrollIndicators(.hidden)
        .background(BrandBackground())
        .safeAreaInset(edge: .top, spacing: 0) { navigationBar }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear(perform: viewModel.loadIfNeeded)
    }
}

private extension HomeView {
    var navigationBar: some View {
        HStack(spacing: Dimensions.Spacing.small) {
            Image.Brand.logo
                .resizable()
                .scaledToFit()
                .frame(width: Dimensions.Home.logoSize, height: Dimensions.Home.logoSize)
                .accessibilityHidden(true)

            Text(Strings.appName)
                .font(.title2.bold())
                .accessibilityAddTraits(.isHeader)

            Spacer()

            IconButton(image: .Icon.search, label: Strings.Search.title) {
                router.openSearch()
            }
            .accessibilityIdentifier("home.search")
        }
        .foregroundColor(.black)
        .padding(.horizontal, Dimensions.Spacing.medium)
        .padding(.vertical, Dimensions.Spacing.small)
        .background(LinearGradient.brand.ignoresSafeArea(edges: .top))
    }
}
