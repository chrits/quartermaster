import SwiftUI
import SwiftData

struct ThruHullsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(
        filter: #Predicate<ThruHull> { $0.deletedAt == nil },
        sort: \ThruHull.name
    ) private var thruHulls: [ThruHull]

    @State private var showingAddSheet = false
    @State private var selectedThruHull: ThruHull?

    private var groupedBySection: [(section: HullSection, items: [ThruHull])] {
        let grouped = Dictionary(grouping: thruHulls) { $0.hullSection }
        return HullSection.allCases.compactMap { section in
            guard let items = grouped[section], !items.isEmpty else { return nil }
            return (section: section, items: items)
        }
    }

    var body: some View {
        List {
            if thruHulls.isEmpty {
                ContentUnavailableView(
                    "No Thru-Hulls",
                    systemImage: "drop.circle",
                    description: Text("Add your thru-hulls to track their location and condition")
                )
            } else {
                ForEach(groupedBySection, id: \.section) { group in
                    Section(group.section.rawValue) {
                        ForEach(group.items) { thruHull in
                            Button {
                                selectedThruHull = thruHull
                            } label: {
                                ThruHullRow(thruHull: thruHull)
                            }
                        }
                        .onDelete { indexSet in
                            for index in indexSet {
                                group.items[index].deletedAt = Date()
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Thru-Hulls")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Add", systemImage: "plus") {
                    showingAddSheet = true
                }
            }
        }
        .sheet(isPresented: $showingAddSheet) {
            AddThruHullSheet()
        }
        .sheet(item: $selectedThruHull) { thruHull in
            ThruHullDetailSheet(thruHull: thruHull)
        }
    }
}

// MARK: - ThruHull Row

private struct ThruHullRow: View {
    let thruHull: ThruHull

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(systemName: thruHull.position == .belowWaterline ? "drop.fill" : "drop")
                .font(.title3)
                .foregroundStyle(thruHull.position == .belowWaterline ? Color.navyPrimary : Color.navyLight)
                .frame(width: 32)

            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(thruHull.name)
                    .font(.bodyMedium)
                    .foregroundStyle(Color.textPrimary)

                HStack(spacing: Theme.Spacing.xs) {
                    Text(thruHull.purpose)
                        .font(.captionRegular)
                        .foregroundStyle(Color.textSecondary)

                    Text("•")
                        .foregroundStyle(Color.textSecondary)

                    Text(thruHull.side.rawValue)
                        .font(.captionRegular)
                        .foregroundStyle(Color.textSecondary)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: Theme.Spacing.xxs) {
                Text(thruHull.material.rawValue)
                    .font(.captionMedium)
                    .foregroundStyle(Color.textSecondary)

                if thruHull.isDoubleClamped {
                    Text("Double clamped")
                        .font(.captionRegular)
                        .foregroundStyle(Color.statusOK)
                }
            }
        }
        .padding(.vertical, Theme.Spacing.xxs)
    }
}

// MARK: - Add Sheet

private struct AddThruHullSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var purpose = ""
    @State private var section: HullSection = .midship
    @State private var side: HullSide = .port
    @State private var position: HullPosition = .belowWaterline

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Name", text: $name)
                    TextField("Purpose", text: $purpose)
                }

                Section("Location") {
                    Picker("Hull Section", selection: $section) {
                        ForEach(HullSection.allCases) { s in
                            Text(s.rawValue).tag(s)
                        }
                    }

                    Picker("Side", selection: $side) {
                        ForEach(HullSide.allCases) { s in
                            Text(s.rawValue).tag(s)
                        }
                    }

                    Picker("Position", selection: $position) {
                        ForEach(HullPosition.allCases) { p in
                            Text(p.rawValue).tag(p)
                        }
                    }
                }
            }
            .navigationTitle("Add Thru-Hull")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let thruHull = ThruHull(name: name, purpose: purpose)
                        thruHull.hullSection = section
                        thruHull.side = side
                        thruHull.position = position
                        modelContext.insert(thruHull)
                        dismiss()
                    }
                    .disabled(name.isEmpty || purpose.isEmpty)
                }
            }
        }
    }
}

// MARK: - Detail Sheet

private struct ThruHullDetailSheet: View {
    @Bindable var thruHull: ThruHull
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("General") {
                    TextField("Name", text: $thruHull.name)
                    TextField("Purpose", text: $thruHull.purpose)

                    TextField("Compartment", text: Binding(
                        get: { thruHull.compartment ?? "" },
                        set: { thruHull.compartment = $0.isEmpty ? nil : $0 }
                    ))
                }

                Section("Location") {
                    Picker("Hull Section", selection: $thruHull.hullSection) {
                        ForEach(HullSection.allCases) { section in
                            Text(section.rawValue).tag(section)
                        }
                    }

                    Picker("Side", selection: $thruHull.side) {
                        ForEach(HullSide.allCases) { side in
                            Text(side.rawValue).tag(side)
                        }
                    }

                    Picker("Position", selection: $thruHull.position) {
                        ForEach(HullPosition.allCases) { position in
                            Text(position.rawValue).tag(position)
                        }
                    }
                }

                Section("Details") {
                    Picker("Material", selection: $thruHull.material) {
                        ForEach(ThruHullMaterial.allCases) { material in
                            Text(material.rawValue).tag(material)
                        }
                    }

                    Picker("Hose Condition", selection: $thruHull.hoseCondition) {
                        ForEach(ComponentCondition.allCases) { condition in
                            Text(condition.rawValue).tag(condition)
                        }
                    }

                    Toggle("Double Clamped", isOn: $thruHull.isDoubleClamped)
                }

                Section("Maintenance") {
                    DatePicker(
                        "Install Date",
                        selection: Binding(
                            get: { thruHull.installDate ?? Date() },
                            set: { thruHull.installDate = $0 }
                        ),
                        displayedComponents: .date
                    )

                    DatePicker(
                        "Last Exercised",
                        selection: Binding(
                            get: { thruHull.lastExercisedDate ?? Date() },
                            set: { thruHull.lastExercisedDate = $0 }
                        ),
                        displayedComponents: .date
                    )
                }

                Section("Notes") {
                    TextField("Notes", text: Binding(
                        get: { thruHull.notes ?? "" },
                        set: { thruHull.notes = $0.isEmpty ? nil : $0 }
                    ), axis: .vertical)
                    .lineLimit(3...6)
                }
            }
            .navigationTitle(thruHull.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        thruHull.modifiedAt = Date()
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        ThruHullsView()
    }
    .modelContainer(for: ThruHull.self)
}
