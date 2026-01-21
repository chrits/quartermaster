import SwiftUI
import SwiftData

struct VoyagesView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(
        filter: #Predicate<Voyage> { $0.deletedAt == nil },
        sort: \Voyage.departureDate,
        order: .reverse
    ) private var voyages: [Voyage]

    @State private var viewModel = VoyagesViewModel()

    private var activeVoyages: [Voyage] {
        voyages.filter { !$0.isComplete }
    }

    private var completedVoyages: [Voyage] {
        voyages.filter { $0.isComplete }
    }

    var body: some View {
        NavigationStack {
            List {
                if voyages.isEmpty {
                    ContentUnavailableView(
                        "No Voyages",
                        systemImage: "map",
                        description: Text("Log your voyages to track passages and fuel consumption")
                    )
                } else {
                    if !activeVoyages.isEmpty {
                        Section("In Progress") {
                            ForEach(activeVoyages) { voyage in
                                NavigationLink {
                                    VoyageDetailView(voyage: voyage)
                                } label: {
                                    VoyageRow(voyage: voyage)
                                }
                            }
                        }
                    }

                    if !completedVoyages.isEmpty {
                        Section("Completed") {
                            ForEach(completedVoyages) { voyage in
                                NavigationLink {
                                    VoyageDetailView(voyage: voyage)
                                } label: {
                                    VoyageRow(voyage: voyage)
                                }
                            }
                            .onDelete { indexSet in
                                for index in indexSet {
                                    completedVoyages[index].deletedAt = Date()
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Voyages")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("New", systemImage: "plus") {
                        viewModel.showingNewVoyage = true
                    }
                }
            }
            .sheet(isPresented: $viewModel.showingNewVoyage) {
                NewVoyageView()
            }
        }
    }
}

// MARK: - Voyage Row

private struct VoyageRow: View {
    let voyage: Voyage

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(systemName: voyage.isComplete ? "checkmark.circle.fill" : "circle.dotted")
                .font(.title2)
                .foregroundStyle(voyage.isComplete ? Color.statusOK : Color.brassAccent)

            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                if let arrivalPort = voyage.arrivalPort {
                    Text("\(voyage.departurePort) → \(arrivalPort)")
                        .font(.bodyMedium)
                        .foregroundStyle(Color.textPrimary)
                } else {
                    Text("From \(voyage.departurePort)")
                        .font(.bodyMedium)
                        .foregroundStyle(Color.textPrimary)
                }

                Text(voyage.departureDate.formatted(date: .abbreviated, time: .omitted))
                    .font(.captionRegular)
                    .foregroundStyle(Color.textSecondary)
            }

            Spacer()

            if let distance = voyage.distanceNM {
                Text(distance, format: .number.precision(.fractionLength(1)))
                    .font(.captionMedium)
                    .foregroundStyle(Color.textSecondary)
                + Text(" nm")
                    .font(.captionRegular)
                    .foregroundStyle(Color.textSecondary)
            }
        }
        .padding(.vertical, Theme.Spacing.xxs)
    }
}

#Preview {
    VoyagesView()
        .modelContainer(for: Voyage.self)
}
