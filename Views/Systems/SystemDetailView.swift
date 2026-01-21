import SwiftUI

// This file contains shared detail view components for systems

// MARK: - Status Row

struct StatusRow: View {
    let title: String
    let status: EquipmentStatus

    var body: some View {
        HStack {
            Text(title)
                .font(.bodyRegular)
                .foregroundStyle(Color.textPrimary)

            Spacer()

            StatusBadge(status: status)
        }
    }
}

// MARK: - Date Row

struct DateRow: View {
    let title: String
    let date: Date?

    var body: some View {
        HStack {
            Text(title)
                .font(.bodyRegular)
                .foregroundStyle(Color.textPrimary)

            Spacer()

            if let date {
                Text(date.formatted(date: .abbreviated, time: .omitted))
                    .font(.bodyRegular)
                    .foregroundStyle(Color.textSecondary)
            } else {
                Text("Not set")
                    .font(.bodyRegular)
                    .foregroundStyle(Color.textSecondary)
            }
        }
    }
}

// MARK: - Info Row

struct InfoRow: View {
    let title: String
    let value: String?

    var body: some View {
        HStack {
            Text(title)
                .font(.bodyRegular)
                .foregroundStyle(Color.textPrimary)

            Spacer()

            Text(value ?? "—")
                .font(.bodyRegular)
                .foregroundStyle(Color.textSecondary)
        }
    }
}
