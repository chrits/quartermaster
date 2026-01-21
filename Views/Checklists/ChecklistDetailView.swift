import SwiftUI
import SwiftData

struct ChecklistDetailView: View {
    let template: ChecklistTemplate

    @Environment(\.modelContext) private var modelContext
    @Query private var instances: [ChecklistInstance]
    @State private var viewModel = ChecklistViewModel()

    private var templateInstances: [ChecklistInstance] {
        instances
            .filter { $0.template?.id == template.id && $0.deletedAt == nil }
            .sorted { $0.startedAt > $1.startedAt }
    }

    private var groupedItems: [(section: String?, items: [ChecklistTemplateItem])] {
        let sections = Set(template.items.map { $0.section })
        return sections.sorted { ($0 ?? "") < ($1 ?? "") }.map { section in
            let items = template.items
                .filter { $0.section == section }
                .sorted { $0.sortOrder < $1.sortOrder }
            return (section: section, items: items)
        }
    }

    var body: some View {
        List {
            Section {
                HStack {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(template.category.rawValue)
                            .font(.captionMedium)
                            .foregroundStyle(Color.textSecondary)

                        Text("\(template.items.count) items")
                            .font(.bodySmall)
                            .foregroundStyle(Color.textSecondary)
                    }

                    Spacer()

                    Button("Start Checklist", systemImage: "play.fill") {
                        viewModel.startChecklist(from: template, in: modelContext)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Color.brassAccent)
                }
            }

            ForEach(groupedItems, id: \.section) { group in
                Section(group.section ?? "Items") {
                    ForEach(group.items) { item in
                        HStack(spacing: Theme.Spacing.sm) {
                            Image(systemName: "circle")
                                .font(.bodySmall)
                                .foregroundStyle(Color.textSecondary)

                            Text(item.text)
                                .font(.bodyRegular)
                                .foregroundStyle(Color.textPrimary)
                        }
                    }
                }
            }

            if !templateInstances.isEmpty {
                Section("History") {
                    ForEach(templateInstances.prefix(5)) { instance in
                        NavigationLink {
                            ChecklistHistoryDetailView(instance: instance)
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                                    Text(instance.startedAt.formatted(date: .abbreviated, time: .shortened))
                                        .font(.bodyMedium)
                                        .foregroundStyle(Color.textPrimary)

                                    if instance.isComplete {
                                        Text("Completed")
                                            .font(.captionRegular)
                                            .foregroundStyle(Color.statusOK)
                                    } else {
                                        Text("In Progress")
                                            .font(.captionRegular)
                                            .foregroundStyle(Color.brassAccent)
                                    }
                                }

                                Spacer()

                                if instance.completedWithExceptions {
                                    Image(systemName: "exclamationmark.triangle")
                                        .foregroundStyle(Color.statusDueSoon)
                                }
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle(template.name)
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

// MARK: - History Detail View

struct ChecklistHistoryDetailView: View {
    let instance: ChecklistInstance

    private var groupedItems: [(section: String?, items: [ChecklistInstanceItem])] {
        let sections = Set(instance.items.map { $0.section })
        return sections.sorted { ($0 ?? "") < ($1 ?? "") }.map { section in
            let items = instance.items
                .filter { $0.section == section }
                .sorted { $0.sortOrder < $1.sortOrder }
            return (section: section, items: items)
        }
    }

    var body: some View {
        List {
            Section {
                LabeledContent("Started", value: instance.startedAt.formatted(date: .abbreviated, time: .shortened))

                if let completedAt = instance.completedAt {
                    LabeledContent("Completed", value: completedAt.formatted(date: .abbreviated, time: .shortened))
                }

                if instance.completedWithExceptions {
                    HStack {
                        Text("Completed with exceptions")
                            .foregroundStyle(Color.statusDueSoon)
                        Spacer()
                        Image(systemName: "exclamationmark.triangle")
                            .foregroundStyle(Color.statusDueSoon)
                    }
                }

                if let notes = instance.exceptionNotes, !notes.isEmpty {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Text("Notes")
                            .font(.captionMedium)
                            .foregroundStyle(Color.textSecondary)
                        Text(notes)
                            .font(.bodyRegular)
                    }
                }
            }

            ForEach(groupedItems, id: \.section) { group in
                Section(group.section ?? "Items") {
                    ForEach(group.items) { item in
                        HStack(spacing: Theme.Spacing.sm) {
                            Image(systemName: item.isCompleted ? "checkmark.circle.fill" : (item.skipped ? "arrow.right.circle.fill" : "circle"))
                                .foregroundStyle(item.isCompleted ? Color.statusOK : (item.skipped ? Color.statusDueSoon : Color.textSecondary))

                            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                                Text(item.text)
                                    .font(.bodyRegular)
                                    .foregroundStyle(Color.textPrimary)
                                    .strikethrough(item.isCompleted)

                                if item.skipped, let reason = item.skipReason {
                                    Text("Skipped: \(reason)")
                                        .font(.captionRegular)
                                        .foregroundStyle(Color.statusDueSoon)
                                }
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle(instance.templateName)
    }
}
