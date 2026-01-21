import SwiftUI
import SwiftData

struct SafetyEquipmentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(
        filter: #Predicate<SafetyEquipment> { $0.deletedAt == nil },
        sort: \SafetyEquipment.name
    ) private var equipment: [SafetyEquipment]

    @State private var showingAddSheet = false
    @State private var selectedEquipment: SafetyEquipment?

    private var groupedByType: [(type: SafetyEquipmentType, items: [SafetyEquipment])] {
        let grouped = Dictionary(grouping: equipment) { $0.equipmentType }
        return SafetyEquipmentType.allCases.compactMap { type in
            guard let items = grouped[type], !items.isEmpty else { return nil }
            return (type: type, items: items)
        }
    }

    var body: some View {
        List {
            if equipment.isEmpty {
                ContentUnavailableView(
                    "No Safety Equipment",
                    systemImage: "lifepreserver",
                    description: Text("Add your safety equipment to track inspections and expiration dates")
                )
            } else {
                ForEach(groupedByType, id: \.type) { group in
                    Section(group.type.rawValue) {
                        ForEach(group.items) { item in
                            Button {
                                selectedEquipment = item
                            } label: {
                                SafetyEquipmentRow(equipment: item)
                            }
                        }
                        .onDelete { indexSet in
                            for index in indexSet {
                                let item = group.items[index]
                                item.deletedAt = Date()
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Safety Equipment")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Add", systemImage: "plus") {
                    showingAddSheet = true
                }
            }
        }
        .sheet(isPresented: $showingAddSheet) {
            AddSafetyEquipmentSheet()
        }
        .sheet(item: $selectedEquipment) { equipment in
            SafetyEquipmentDetailSheet(equipment: equipment)
        }
    }
}

// MARK: - Equipment Row

private struct SafetyEquipmentRow: View {
    let equipment: SafetyEquipment

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(systemName: equipment.equipmentType.systemImage)
                .font(.title3)
                .foregroundStyle(equipment.status.color)
                .frame(width: 32)

            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(equipment.name)
                    .font(.bodyMedium)
                    .foregroundStyle(Color.textPrimary)

                if let location = equipment.location {
                    Text(location)
                        .font(.captionRegular)
                        .foregroundStyle(Color.textSecondary)
                }
            }

            Spacer()

            StatusBadge(status: equipment.status)
        }
        .padding(.vertical, Theme.Spacing.xxs)
    }
}

// MARK: - Add Sheet

private struct AddSafetyEquipmentSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var selectedType: SafetyEquipmentType = .fireExtinguisher

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Name", text: $name)

                    Picker("Type", selection: $selectedType) {
                        ForEach(SafetyEquipmentType.allCases) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                }
            }
            .navigationTitle("Add Equipment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let equipment = SafetyEquipment(name: name, equipmentType: selectedType)
                        modelContext.insert(equipment)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
}

// MARK: - Detail Sheet

private struct SafetyEquipmentDetailSheet: View {
    @Bindable var equipment: SafetyEquipment
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("General") {
                    TextField("Name", text: $equipment.name)

                    Picker("Type", selection: $equipment.equipmentType) {
                        ForEach(SafetyEquipmentType.allCases) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }

                    TextField("Location", text: Binding(
                        get: { equipment.location ?? "" },
                        set: { equipment.location = $0.isEmpty ? nil : $0 }
                    ))
                }

                Section("Details") {
                    TextField("Manufacturer", text: Binding(
                        get: { equipment.manufacturer ?? "" },
                        set: { equipment.manufacturer = $0.isEmpty ? nil : $0 }
                    ))

                    TextField("Model", text: Binding(
                        get: { equipment.model ?? "" },
                        set: { equipment.model = $0.isEmpty ? nil : $0 }
                    ))

                    TextField("Serial Number", text: Binding(
                        get: { equipment.serialNumber ?? "" },
                        set: { equipment.serialNumber = $0.isEmpty ? nil : $0 }
                    ))
                }

                Section("Dates") {
                    DatePicker(
                        "Purchase Date",
                        selection: Binding(
                            get: { equipment.purchaseDate ?? Date() },
                            set: { equipment.purchaseDate = $0 }
                        ),
                        displayedComponents: .date
                    )

                    DatePicker(
                        "Expiry Date",
                        selection: Binding(
                            get: { equipment.expiryDate ?? Date() },
                            set: { equipment.expiryDate = $0 }
                        ),
                        displayedComponents: .date
                    )

                    DatePicker(
                        "Last Service",
                        selection: Binding(
                            get: { equipment.lastServiceDate ?? Date() },
                            set: { equipment.lastServiceDate = $0 }
                        ),
                        displayedComponents: .date
                    )

                    DatePicker(
                        "Next Service",
                        selection: Binding(
                            get: { equipment.nextServiceDate ?? Date() },
                            set: { equipment.nextServiceDate = $0 }
                        ),
                        displayedComponents: .date
                    )
                }

                Section("Notes") {
                    TextField("Notes", text: Binding(
                        get: { equipment.notes ?? "" },
                        set: { equipment.notes = $0.isEmpty ? nil : $0 }
                    ), axis: .vertical)
                    .lineLimit(3...6)
                }
            }
            .navigationTitle(equipment.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        equipment.modifiedAt = Date()
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        SafetyEquipmentView()
    }
    .modelContainer(for: SafetyEquipment.self)
}
