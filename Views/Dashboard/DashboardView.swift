import SwiftUI
import SwiftData

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SafetyEquipment.name) private var safetyEquipment: [SafetyEquipment]
    @Query(sort: \Document.name) private var documents: [Document]
    @Query(sort: \ChecklistInstance.startedAt, order: .reverse) private var checklistInstances: [ChecklistInstance]

    @State private var viewModel = DashboardViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    if !viewModel.overdueItems.isEmpty {
                        AttentionSection(
                            title: "Overdue",
                            items: viewModel.overdueItems
                        )
                    }

                    if !viewModel.dueSoonItems.isEmpty {
                        AttentionSection(
                            title: "Due Soon",
                            items: viewModel.dueSoonItems
                        )
                    }

                    if viewModel.overdueItems.isEmpty && viewModel.dueSoonItems.isEmpty {
                        AllClearCard()
                    }

                    RecentActivitySection(activities: viewModel.recentActivity)
                }
                .padding(Theme.Spacing.md)
            }
            .background(Color.backgroundPrimary)
            .navigationTitle("Quartermaster")
            .onAppear {
                viewModel.refresh(
                    safetyEquipment: safetyEquipment,
                    documents: documents,
                    checklistInstances: checklistInstances
                )
            }
            .onChange(of: safetyEquipment.count) {
                viewModel.refresh(
                    safetyEquipment: safetyEquipment,
                    documents: documents,
                    checklistInstances: checklistInstances
                )
            }
            .onChange(of: documents.count) {
                viewModel.refresh(
                    safetyEquipment: safetyEquipment,
                    documents: documents,
                    checklistInstances: checklistInstances
                )
            }
        }
    }
}

// MARK: - Attention Section

private struct AttentionSection: View {
    let title: String
    let items: [AttentionItem]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionHeader(title: title, subtitle: "\(items.count) items need attention")

            ForEach(items) { item in
                AttentionItemCard(item: item)
            }
        }
    }
}

// MARK: - All Clear Card

private struct AllClearCard: View {
    var body: some View {
        CardView {
            VStack(spacing: Theme.Spacing.md) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 48))
                    .foregroundStyle(Color.statusOK)

                Text("All Clear")
                    .font(.heading2)
                    .foregroundStyle(Color.textPrimary)

                Text("No items need attention")
                    .font(.bodyRegular)
                    .foregroundStyle(Color.textSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, Theme.Spacing.lg)
        }
    }
}

#Preview {
    DashboardView()
        .modelContainer(for: [SafetyEquipment.self, Document.self, ChecklistInstance.self])
}
