import SwiftUI
import SwiftData

struct ChecklistHistoryView: View {
    @Query(
        filter: #Predicate<ChecklistInstance> { $0.completedAt != nil && $0.deletedAt == nil },
        sort: \ChecklistInstance.completedAt,
        order: .reverse
    ) private var completedInstances: [ChecklistInstance]

    private var groupedByMonth: [(month: String, instances: [ChecklistInstance])] {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"

        let grouped = Dictionary(grouping: completedInstances) { instance -> String in
            formatter.string(from: instance.completedAt ?? instance.startedAt)
        }

        return grouped
            .sorted { $0.key > $1.key }
            .map { (month: $0.key, instances: $0.value) }
    }

    var body: some View {
        List {
            if completedInstances.isEmpty {
                ContentUnavailableView(
                    "No History",
                    systemImage: "clock",
                    description: Text("Completed checklists will appear here")
                )
            } else {
                ForEach(groupedByMonth, id: \.month) { group in
                    Section(group.month) {
                        ForEach(group.instances) { instance in
                            NavigationLink {
                                ChecklistHistoryDetailView(instance: instance)
                            } label: {
                                HistoryRow(instance: instance)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("History")
    }
}

private struct HistoryRow: View {
    let instance: ChecklistInstance

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(systemName: instance.completedWithExceptions ? "exclamationmark.circle.fill" : "checkmark.circle.fill")
                .font(.title2)
                .foregroundStyle(instance.completedWithExceptions ? Color.statusDueSoon : Color.statusOK)

            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(instance.templateName)
                    .font(.bodyMedium)
                    .foregroundStyle(Color.textPrimary)

                if let completedAt = instance.completedAt {
                    Text(completedAt.formatted(date: .abbreviated, time: .shortened))
                        .font(.captionRegular)
                        .foregroundStyle(Color.textSecondary)
                }
            }

            Spacer()

            if instance.completedWithExceptions {
                Text("Exceptions")
                    .font(.captionRegular)
                    .foregroundStyle(Color.statusDueSoon)
            }
        }
    }
}

#Preview {
    NavigationStack {
        ChecklistHistoryView()
    }
    .modelContainer(for: ChecklistInstance.self)
}
