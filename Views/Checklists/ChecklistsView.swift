import SwiftUI
import SwiftData

struct ChecklistsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ChecklistTemplate.sortOrder) private var templates: [ChecklistTemplate]
    @Query(
        filter: #Predicate<ChecklistInstance> { $0.completedAt == nil && $0.deletedAt == nil },
        sort: \ChecklistInstance.startedAt,
        order: .reverse
    ) private var inProgressInstances: [ChecklistInstance]

    @State private var viewModel = ChecklistViewModel()
    @State private var selectedCategory: ChecklistCategory?

    var body: some View {
        NavigationStack {
            List {
                if !inProgressInstances.isEmpty {
                    Section("In Progress") {
                        ForEach(inProgressInstances) { instance in
                            InProgressChecklistRow(instance: instance) {
                                viewModel.resumeChecklist(instance)
                            }
                        }
                    }
                }

                ForEach(ChecklistCategory.allCases) { category in
                    let categoryTemplates = templates.filter {
                        $0.category == category && $0.deletedAt == nil
                    }

                    if !categoryTemplates.isEmpty {
                        Section(category.rawValue) {
                            ForEach(categoryTemplates) { template in
                                ChecklistTemplateRow(template: template) {
                                    viewModel.startChecklist(from: template, in: modelContext)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Checklists")
            .sheet(isPresented: $viewModel.showingExecution) {
                if let instance = viewModel.activeInstance {
                    ChecklistExecutionView(
                        instance: instance,
                        onComplete: { withExceptions, notes in
                            viewModel.completeChecklist(withExceptions: withExceptions, notes: notes)
                        }
                    )
                }
            }
        }
    }
}

// MARK: - Template Row

private struct ChecklistTemplateRow: View {
    let template: ChecklistTemplate
    let onStart: () -> Void

    var body: some View {
        Button(action: onStart) {
            HStack(spacing: Theme.Spacing.md) {
                Image(systemName: template.category.systemImage)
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

                Image(systemName: "play.circle.fill")
                    .font(.title2)
                    .foregroundStyle(Color.brassAccent)
            }
            .padding(.vertical, Theme.Spacing.xs)
        }
    }
}

// MARK: - In Progress Row

private struct InProgressChecklistRow: View {
    let instance: ChecklistInstance
    let onResume: () -> Void

    var body: some View {
        Button(action: onResume) {
            HStack(spacing: Theme.Spacing.md) {
                CircularProgressView(progress: instance.completionPercentage)
                    .frame(width: 32, height: 32)

                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(instance.templateName)
                        .font(.bodyMedium)
                        .foregroundStyle(Color.textPrimary)

                    Text("\(instance.pendingItemsCount) items remaining")
                        .font(.captionRegular)
                        .foregroundStyle(Color.textSecondary)
                }

                Spacer()

                Text("Resume")
                    .font(.captionMedium)
                    .foregroundStyle(Color.brassAccent)
            }
            .padding(.vertical, Theme.Spacing.xs)
        }
    }
}

// MARK: - Circular Progress

private struct CircularProgressView: View {
    let progress: Double

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.backgroundSecondary, lineWidth: 3)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(Color.brassAccent, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .rotationEffect(.degrees(-90))

            Text(progress, format: .percent.precision(.fractionLength(0)))
                .font(.system(size: 9, weight: .medium))
                .foregroundStyle(Color.textSecondary)
        }
    }
}

#Preview {
    ChecklistsView()
        .modelContainer(for: [ChecklistTemplate.self, ChecklistInstance.self])
}
