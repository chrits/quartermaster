import SwiftUI

struct AttentionItemCard: View {
    let item: AttentionItem

    var body: some View {
        CardView {
            HStack(spacing: Theme.Spacing.md) {
                Circle()
                    .fill(item.status.color)
                    .frame(width: 12, height: 12)

                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(item.title)
                        .font(.bodyMedium)
                        .foregroundStyle(Color.textPrimary)

                    Text(item.subtitle)
                        .font(.bodySmall)
                        .foregroundStyle(Color.textSecondary)
                }

                Spacer()

                if let dueDate = item.dueDate {
                    VStack(alignment: .trailing, spacing: Theme.Spacing.xxs) {
                        Text(formattedDueDate(dueDate))
                            .font(.captionMedium)
                            .foregroundStyle(item.status.color)

                        Text(relativeDateString(dueDate))
                            .font(.captionRegular)
                            .foregroundStyle(Color.textSecondary)
                    }
                }

                Image(systemName: "chevron.right")
                    .font(.captionRegular)
                    .foregroundStyle(Color.textSecondary)
            }
        }
    }

    private func formattedDueDate(_ date: Date) -> String {
        date.formatted(date: .abbreviated, time: .omitted)
    }

    private func relativeDateString(_ date: Date) -> String {
        let now = Date()
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: now, to: date)

        guard let days = components.day else { return "" }

        if days < 0 {
            return "\(abs(days)) days overdue"
        } else if days == 0 {
            return "Due today"
        } else if days == 1 {
            return "Due tomorrow"
        } else {
            return "Due in \(days) days"
        }
    }
}

#Preview {
    VStack(spacing: Theme.Spacing.md) {
        AttentionItemCard(item: AttentionItem(
            id: UUID(),
            title: "Fire Extinguisher",
            subtitle: "Fire Extinguisher",
            status: .overdue,
            dueDate: Calendar.current.date(byAdding: .day, value: -5, to: Date()),
            type: .safetyEquipment
        ))

        AttentionItemCard(item: AttentionItem(
            id: UUID(),
            title: "Flares",
            subtitle: "Flares",
            status: .dueSoon,
            dueDate: Calendar.current.date(byAdding: .day, value: 15, to: Date()),
            type: .safetyEquipment
        ))
    }
    .padding()
}
