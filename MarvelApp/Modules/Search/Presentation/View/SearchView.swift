import SwiftUI

struct SearchView: View {
    @EnvironmentObject private var router: AppRouter
    @StateObject private var viewModel: SearchViewModel
    @State private var isShowingCategories = false
    @FocusState private var isSearchFocused: Bool

    private let columns = [GridItem(.adaptive(minimum: Dimensions.Search.minimumColumnWidth), spacing: Dimensions.Spacing.compact)]

    init(viewModel: @autoclosure @escaping () -> SearchViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel())
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            content
        }
        .background(Color.white.ignoresSafeArea())
        .navigationTitle(Strings.Search.title)
        .navigationBarTitleDisplayMode(.inline)
        // The header's gradient continues behind the system bar.
        .toolbarBackground(.hidden, for: .navigationBar)
        .tint(.black)
        .onAppear(perform: viewModel.loadIfNeeded)
        .sheet(isPresented: $isShowingCategories) {
            CategoryPickerView(selected: viewModel.category) { category in
                viewModel.select(category)
                isShowingCategories = false
            }
        }
    }
}

// MARK: - Header
private extension SearchView {
    var header: some View {
        VStack(spacing: Dimensions.Spacing.compact) {
            searchField
            categoryButton
        }
        .foregroundColor(.black)
        .padding(.horizontal, Dimensions.Spacing.medium)
        .padding(.bottom, Dimensions.Spacing.medium)
        .background(LinearGradient.brand.ignoresSafeArea(edges: .top))
    }

    var searchField: some View {
        HStack(spacing: Dimensions.Spacing.small) {
            Image.Icon.search
                .foregroundColor(.Text.secondary)
                .accessibilityHidden(true)

            TextField("", text: $viewModel.searchText, prompt: Text(Strings.Search.placeholder).foregroundColor(.Text.secondary))
                .foregroundColor(.Text.primary)
                .focused($isSearchFocused)
                .submitLabel(.search)
                .autocorrectionDisabled()
                .onSubmit(viewModel.search)
                .accessibilityLabel(Strings.Search.placeholder)
                .accessibilityIdentifier("search.field")

            if !viewModel.searchText.isEmpty {
                IconButton(image: .Icon.clear, label: Strings.Search.clear) {
                    viewModel.searchText = ""
                }
                .foregroundColor(.Text.secondary)
            }
        }
        .padding(.leading, Dimensions.Spacing.compact)
        .frame(minHeight: Dimensions.Search.fieldHeight)
        .background(.white, in: RoundedRectangle(cornerRadius: Dimensions.Radius.small))
        .shadow(color: .shadow.opacity(0.2), radius: 6, y: 1)
    }

    var categoryButton: some View {
        Button {
            isSearchFocused = false
            isShowingCategories = true
        } label: {
            HStack {
                Text("\(Strings.Search.type): \(viewModel.category.title)")
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Image.Icon.expand
            }
            .padding(.horizontal, Dimensions.Spacing.compact)
            .frame(minHeight: Dimensions.minimumTapSize)
            .background(.white.opacity(0.35), in: RoundedRectangle(cornerRadius: Dimensions.Radius.small))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("search.category")
    }
}

// MARK: - Content
private extension SearchView {
    @ViewBuilder
    var content: some View {
        switch viewModel.state {
        case .loading:
            ProgressView()
                .tint(.Brand.end)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .failed(let message):
            MessageView(message: message, actionTitle: Strings.General.retry, color: .Text.primary, action: viewModel.search)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .loaded where viewModel.items.isEmpty:
            MessageView(message: Strings.Search.noResults, color: .Text.primary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .loaded:
            results
        }
    }

    var results: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: Dimensions.Spacing.compact) {
                ForEach(viewModel.items) { item in
                    Button { router.openDetails(item) } label: {
                        CatalogCardView(item: item, height: Dimensions.Search.cardHeight)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("search.item.\(item.id)")
                    .onAppear { viewModel.itemDidAppear(item) }
                }
            }
            .padding(Dimensions.Spacing.medium)

            nextPageRow
        }
        .scrollDismissesKeyboard(.immediately)
    }

    @ViewBuilder
    var nextPageRow: some View {
        switch viewModel.nextPageState {
        case .idle where viewModel.reachedLimit:
            MessageView(message: Strings.Search.reachedLimit, color: .Text.primary)
                .padding(.bottom, Dimensions.Spacing.large)
                .accessibilityIdentifier("search.limit")
        case .idle:
            EmptyView()
        case .loading:
            ProgressView().padding()
        case .failed(let message):
            MessageView(message: message, actionTitle: Strings.General.retry, color: .Text.primary, action: viewModel.loadNextPage)
        }
    }
}
