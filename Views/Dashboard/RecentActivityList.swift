import SwiftUI

struct RecentActivitySection: View {
    let activities: [ActivityItem]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionHeader(title: "Recent Activity")

            if activities.isEmpty {
                CardView {
                    HStack {
                        Image(systemName: "clock")
                            .foregroundStyle(Color.textSecondary)
                        Text("No recent activity")
                            .font(.bodyRegular)
                            .foregroundStyle(Color.textSecondary)
                        Spacer()
                    }
                }
            } else {
                CardView {
                    VStack(spacing: 0) {
                        ForEach(activities.indices, id: \.self) { index in
                            let activity = activities[index]
                            ActivityRow(activity: activity)

                            if index < activities.count - 1 {
                                Divider()
                                    .padding(.leading, Theme.Spacing.xl)
                            }
                        }
                    }
                }
            }
        }
    }
}

private struct ActivityRow: View {
    let activity: ActivityItem

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(systemName: activity.type.systemImage)
                .font(.bodyRegular)
                .foregroundStyle(activity.type.color)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: Theme.Spacing.xxxs) {
                Text(activity.title)
                    .font(.bodyMedium)
                    .foregroundStyle(Color.textPrimary)

                Text(activity.subtitle)
                    .font(.captionRegular)
                    .foregroundStyle(Color.textSecondary)
            }

            Spacer()

            Text(activity.date.formatted(date: .abbreviated, time: .omitted))
                .font(.captionRegular)
                .foregroundStyle(Color.textSecondary)
        }
        .padding(.vertical, Theme.Spacing.sm)
    }
}

extension ActivityType {
    var systemImage: String {
        switch self {
        case .checklistCompleted: "checkmark.circle.fill"
        case .checklistStarted: "play.circle"
        case .equipmentServiced: "wrench.and.screwdriver"
        case .documentAdded: "doc.badge.plus"
        }
    }

    var color: Color {
        switch self {
        case .checklistCompleted: .statusOK
        case .checklistStarted: .brassAccent
        case .equipmentServiced: .navyPrimary
        case .documentAdded: .navyLight
        }
    }
}

#Preview {
    RecentActivitySection(activities: [
        ActivityItem(
            id: UUID(),
            title: "Pre-Departure (Coastal)",
            subtitle: "Completed",
            date: Date(),
            type: .checklistCompleted
        ),
        ActivityItem(
            id: UUID(),
            title: "Fire Extinguisher",
            subtitle: "Serviced",
            date: Calendar.current.date(byAdding: .day, value: -2, to: Date())!,
            type: .equipmentServiced
        ),
    ])
    .padding()
}
