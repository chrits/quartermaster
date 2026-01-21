import SwiftUI
import SwiftData

struct ChecklistTemplateList: View {
    @Query(sort: \ChecklistTemplate.sortOrder) private var templates: [ChecklistTemplate]
    let category: ChecklistCategory
    let onSelect: (ChecklistTemplate) -> Void

    private var filteredTemplates: [ChecklistTemplate] {
        templates.filter { $0.category == category && $0.deletedAt == nil }
    }

    var body: some View {
        List(filteredTemplates) { template in
            Button {
                onSelect(template)
            } label: {
                HStack(spacing: Theme.Spacing.md) {
                    Image(systemName: category.systemImage)
                        .font(.heading3)
                        .foregroundStyle(Color.navyPrimary)
                        .frame(width: 32)

                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(template.name)
                            .font(.bodyMedium)
                            .foregroundStyle(Color.textPrimary)

                        Text("\(template.items.count) items")
                            .font(.captionRegular)
                            .foregroundStyle(Color.textSecondary)
                    }

                    Spacer()

                    if template.isBuiltIn {
                        Text("Built-in")
                            .font(.captionRegular)
                            .foregroundStyle(Color.textSecondary)
                            .padding(.horizontal, Theme.Spacing.xs)
                            .padding(.vertical, Theme.Spacing.xxs)
                            .background(Color.backgroundSecondary)
                            .clipShape(.rect(cornerRadius: Theme.Radius.sm))
                    }
                }
                .padding(.vertical, Theme.Spacing.xs)
            }
        }
        .navigationTitle(category.rawValue)
    }
}
