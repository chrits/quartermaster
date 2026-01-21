import SwiftUI

struct ChecklistExecutionView: View {
    @Bindable var instance: ChecklistInstance
    let onComplete: (Bool, String?) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var showingCompleteSheet = false
    @State private var completeWithExceptions = false
    @State private var exceptionNotes = ""

    private var groupedItems: [(section: String?, items: [ChecklistInstanceItem])] {
        let sections = Set(instance.items.map { $0.section })
        return sections.sorted { ($0 ?? "") < ($1 ?? "") }.map { section in
            let items = instance.items
                .filter { $0.section == section }
                .sorted { $0.sortOrder < $1.sortOrder }
            return (section: section, items: items)
        }
    }

    private var allItemsHandled: Bool {
        instance.items.allSatisfy { $0.isCompleted || $0.skipped }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    ProgressHeader(instance: instance)

                    ForEach(groupedItems, id: \.section) { group in
                        ChecklistSection(
                            section: group.section,
                            items: group.items
                        )
                    }
                }
                .padding(Theme.Spacing.md)
            }
            .background(Color.backgroundPrimary)
            .navigationTitle(instance.templateName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .primaryAction) {
                    Button("Complete") {
                        showingCompleteSheet = true
                    }
                    .disabled(!allItemsHandled)
                }
            }
            .sheet(isPresented: $showingCompleteSheet) {
                CompleteChecklistSheet(
                    hasSkippedItems: instance.items.contains { $0.skipped },
                    completeWithExceptions: $completeWithExceptions,
                    exceptionNotes: $exceptionNotes,
                    onConfirm: {
                        onComplete(completeWithExceptions, exceptionNotes.isEmpty ? nil : exceptionNotes)
                    }
                )
                .presentationDetents([.medium])
            }
        }
    }
}

// MARK: - Progress Header

private struct ProgressHeader: View {
    let instance: ChecklistInstance

    var body: some View {
        CardView {
            VStack(spacing: Theme.Spacing.sm) {
                HStack {
                    Text("Progress")
                        .font(.heading3)
                        .foregroundStyle(Color.textPrimary)
                    Spacer()
                    Text(instance.completionPercentage, format: .percent.precision(.fractionLength(0)))
                        .font(.heading2)
                        .foregroundStyle(Color.brassAccent)
                }

                ProgressView(value: instance.completionPercentage)
                    .tint(Color.brassAccent)

                HStack {
                    let completed = instance.items.filter { $0.isCompleted }.count
                    let skipped = instance.items.filter { $0.skipped }.count
                    let total = instance.items.count

                    Text("\(completed) completed")
                        .font(.captionRegular)
                        .foregroundStyle(Color.statusOK)

                    if skipped > 0 {
                        Text("• \(skipped) skipped")
                            .font(.captionRegular)
                            .foregroundStyle(Color.statusDueSoon)
                    }

                    Spacer()

                    Text("\(total - completed - skipped) remaining")
                        .font(.captionRegular)
                        .foregroundStyle(Color.textSecondary)
                }
            }
        }
    }
}

// MARK: - Checklist Section

private struct ChecklistSection: View {
    let section: String?
    let items: [ChecklistInstanceItem]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            if let section {
                Text(section)
                    .font(.heading3)
                    .foregroundStyle(Color.navyPrimary)
                    .padding(.leading, Theme.Spacing.xs)
            }

            CardView {
                VStack(spacing: 0) {
                    ForEach(items.indices, id: \.self) { index in
                        let item = items[index]
                        ExecutionItemRow(item: item)

                        if index < items.count - 1 {
                            Divider()
                                .padding(.leading, Theme.Spacing.xl)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Execution Item Row

private struct ExecutionItemRow: View {
    @Bindable var item: ChecklistInstanceItem
    @State private var showingSkipSheet = false
    @State private var skipReason = ""

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            Button("Toggle", systemImage: statusIcon) {
                withAnimation(Theme.Animation.quick) {
                    if !item.skipped {
                        item.isCompleted.toggle()
                        item.completedAt = item.isCompleted ? Date() : nil
                    }
                }
            }
            .font(.system(size: 24))
            .foregroundStyle(statusColor)
            .labelStyle(.iconOnly)

            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(item.text)
                    .font(.bodyRegular)
                    .foregroundStyle(item.isCompleted || item.skipped ? Color.textSecondary : Color.textPrimary)
                    .strikethrough(item.isCompleted)

                if item.skipped, let reason = item.skipReason {
                    Text("Skipped: \(reason)")
                        .font(.captionRegular)
                        .foregroundStyle(Color.statusDueSoon)
                }
            }

            Spacer()

            if !item.isCompleted && !item.skipped {
                Menu {
                    Button("Skip item", systemImage: "forward") {
                        showingSkipSheet = true
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.bodyRegular)
                        .foregroundStyle(Color.textSecondary)
                        .padding(Theme.Spacing.xs)
                }
            }
        }
        .padding(.vertical, Theme.Spacing.sm)
        .sheet(isPresented: $showingSkipSheet) {
            SkipItemSheet(
                itemText: item.text,
                reason: $skipReason,
                onConfirm: {
                    item.skipped = true
                    item.skipReason = skipReason
                }
            )
            .presentationDetents([.medium])
        }
    }

    private var statusIcon: String {
        if item.skipped {
            return "arrow.right.circle.fill"
        } else if item.isCompleted {
            return "checkmark.circle.fill"
        } else {
            return "circle"
        }
    }

    private var statusColor: Color {
        if item.skipped {
            return .statusDueSoon
        } else if item.isCompleted {
            return .brassAccent
        } else {
            return .textSecondary
        }
    }
}

// MARK: - Skip Item Sheet

private struct SkipItemSheet: View {
    let itemText: String
    @Binding var reason: String
    let onConfirm: () -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text(itemText)
                        .font(.bodyRegular)
                } header: {
                    Text("Skipping Item")
                }

                Section {
                    TextField("Reason for skipping", text: $reason, axis: .vertical)
                        .lineLimit(3...6)
                } header: {
                    Text("Reason")
                } footer: {
                    Text("Provide a reason for skipping this item")
                }
            }
            .navigationTitle("Skip Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Skip") {
                        onConfirm()
                        dismiss()
                    }
                    .disabled(reason.isEmpty)
                }
            }
        }
    }
}

// MARK: - Complete Checklist Sheet

private struct CompleteChecklistSheet: View {
    let hasSkippedItems: Bool
    @Binding var completeWithExceptions: Bool
    @Binding var exceptionNotes: String
    let onConfirm: () -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                if hasSkippedItems {
                    Section {
                        Toggle("Complete with exceptions", isOn: $completeWithExceptions)
                    } footer: {
                        Text("Some items were skipped. Mark as completed with exceptions if needed.")
                    }
                }

                Section {
                    TextField("Notes (optional)", text: $exceptionNotes, axis: .vertical)
                        .lineLimit(3...6)
                } header: {
                    Text("Completion Notes")
                }
            }
            .navigationTitle("Complete Checklist")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Complete") {
                        onConfirm()
                        dismiss()
                    }
                }
            }
        }
    }
}
