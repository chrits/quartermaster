import SwiftUI
import SwiftData

struct SystemsView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = SystemsViewModel()

    var body: some View {
        NavigationStack {
            List {
                NavigationLink {
                    SafetyEquipmentView()
                } label: {
                    SystemCategoryRow(
                        title: "Safety Equipment",
                        subtitle: "Fire extinguishers, flares, life raft, EPIRB",
                        systemImage: "lifepreserver"
                    )
                }

                NavigationLink {
                    RiggingView()
                } label: {
                    SystemCategoryRow(
                        title: "Rigging",
                        subtitle: "Standing and running rigging",
                        systemImage: "sailboat"
                    )
                }

                NavigationLink {
                    ThruHullsView()
                } label: {
                    SystemCategoryRow(
                        title: "Thru-Hulls",
                        subtitle: "Below waterline penetrations",
                        systemImage: "drop.circle"
                    )
                }
            }
            .navigationTitle("Systems")
        }
    }
}

// MARK: - Category Row

private struct SystemCategoryRow: View {
    let title: String
    let subtitle: String
    let systemImage: String

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(systemName: systemImage)
                .font(.title2)
                .foregroundStyle(Color.navyPrimary)
                .frame(width: 40)

            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(title)
                    .font(.bodyMedium)
                    .foregroundStyle(Color.textPrimary)

                Text(subtitle)
                    .font(.captionRegular)
                    .foregroundStyle(Color.textSecondary)
            }
        }
        .padding(.vertical, Theme.Spacing.xs)
    }
}

#Preview {
    SystemsView()
}
