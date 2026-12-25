import SwiftUI

struct CategoryPickerView: View {
    let selected: CatalogCategory
    let onSelect: (CatalogCategory) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(Strings.Search.chooseType)
                .font(.title3.bold())
                .foregroundColor(.Text.primary)
                .padding(.vertical, Dimensions.Spacing.medium)
                .accessibilityAddTraits(.isHeader)

            ForEach(CatalogCategory.allCases) { category in
                Button { onSelect(category) } label: {
                    HStack {
                        Text(category.title)
                        Spacer()
                        if category == selected { Image.Icon.selected }
                    }
                    .foregroundColor(category == selected ? .Brand.end : .Text.primary)
                    .frame(minHeight: Dimensions.minimumTapSize)
                    .contentShape(Rectangle())
                }
                .accessibilityAddTraits(category == selected ? .isSelected : [])
                .accessibilityIdentifier("category.\(category.rawValue)")
            }
            Spacer(minLength: 0)
        }
        .padding(Dimensions.Spacing.medium)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.ignoresSafeArea())
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }
}
