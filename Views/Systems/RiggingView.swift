import SwiftUI
import SwiftData

struct RiggingView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(
        filter: #Predicate<RiggingComponent> { $0.deletedAt == nil },
        sort: \RiggingComponent.name
    ) private var components: [RiggingComponent]

    @State private var showingAddSheet = false
    @State private var selectedComponent: RiggingComponent?

    private var standingRigging: [RiggingComponent] {
        components.filter { $0.componentType.isStanding }
    }

    private var runningRigging: [RiggingComponent] {
        components.filter { !$0.componentType.isStanding }
    }

    var body: some View {
        List {
            if components.isEmpty {
                ContentUnavailableView(
                    "No Rigging Components",
                    systemImage: "sailboat",
                    description: Text("Add your rigging components to track inspections")
                )
            } else {
                if !standingRigging.isEmpty {
                    Section("Standing Rigging") {
                        ForEach(standingRigging) { component in
                            Button {
                                selectedComponent = component
                            } label: {
                                RiggingRow(component: component)
                            }
                        }
                        .onDelete { indexSet in
                            for index in indexSet {
                                standingRigging[index].deletedAt = Date()
                            }
                        }
                    }
                }

                if !runningRigging.isEmpty {
                    Section("Running Rigging") {
                        ForEach(runningRigging) { component in
                            Button {
                                selectedComponent = component
                            } label: {
                                RiggingRow(component: component)
                            }
                        }
                        .onDelete { indexSet in
                            for index in indexSet {
                                runningRigging[index].deletedAt = Date()
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Rigging")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Add", systemImage: "plus") {
                    showingAddSheet = true
                }
            }
        }
        .sheet(isPresented: $showingAddSheet) {
            AddRiggingSheet()
        }
        .sheet(item: $selectedComponent) { component in
            RiggingDetailSheet(component: component)
        }
    }
}

// MARK: - Rigging Row

private struct RiggingRow: View {
    let component: RiggingComponent

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(systemName: component.componentType.systemImage)
                .font(.title3)
                .foregroundStyle(component.status.color)
                .frame(width: 32)

            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(component.name)
                    .font(.bodyMedium)
                    .foregroundStyle(Color.textPrimary)

                HStack(spacing: Theme.Spacing.xs) {
                    Text(component.componentType.rawValue)
                        .font(.captionRegular)
                        .foregroundStyle(Color.textSecondary)

                    if component.condition != .good && component.condition != .new {
                        Text("•")
                            .foregroundStyle(Color.textSecondary)
                        Text(component.condition.rawValue)
                            .font(.captionRegular)
                            .foregroundStyle(component.condition == .replace ? Color.statusOverdue : Color.statusDueSoon)
                    }
                }
            }

            Spacer()

            StatusBadge(status: component.status)
        }
        .padding(.vertical, Theme.Spacing.xxs)
    }
}

// MARK: - Add Sheet

private struct AddRiggingSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var selectedType: RiggingComponentType = .forestay

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Name", text: $name)

                    Picker("Type", selection: $selectedType) {
                        ForEach(RiggingComponentType.allCases) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                }
            }
            .navigationTitle("Add Rigging")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let component = RiggingComponent(name: name, componentType: selectedType)
                        modelContext.insert(component)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
}

// MARK: - Detail Sheet

private struct RiggingDetailSheet: View {
    @Bindable var component: RiggingComponent
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("General") {
                    TextField("Name", text: $component.name)

                    Picker("Type", selection: $component.componentType) {
                        ForEach(RiggingComponentType.allCases) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }

                    Picker("Condition", selection: $component.condition) {
                        ForEach(ComponentCondition.allCases) { condition in
                            Text(condition.rawValue).tag(condition)
                        }
                    }
                }

                Section("Details") {
                    TextField("Material", text: Binding(
                        get: { component.material ?? "" },
                        set: { component.material = $0.isEmpty ? nil : $0 }
                    ))

                    TextField("Manufacturer", text: Binding(
                        get: { component.manufacturer ?? "" },
                        set: { component.manufacturer = $0.isEmpty ? nil : $0 }
                    ))

                    if let lifespan = component.expectedLifespanYears {
                        LabeledContent("Expected Lifespan", value: "\(lifespan) years")
                    }
                }

                Section("Dates") {
                    DatePicker(
                        "Install Date",
                        selection: Binding(
                            get: { component.installDate ?? Date() },
                            set: { component.installDate = $0 }
                        ),
                        displayedComponents: .date
                    )

                    DatePicker(
                        "Last Inspection",
                        selection: Binding(
                            get: { component.lastInspectionDate ?? Date() },
                            set: { component.lastInspectionDate = $0 }
                        ),
                        displayedComponents: .date
                    )

                    DatePicker(
                        "Next Inspection",
                        selection: Binding(
                            get: { component.nextInspectionDate ?? Date() },
                            set: { component.nextInspectionDate = $0 }
                        ),
                        displayedComponents: .date
                    )
                }

                Section("Inspection Notes") {
                    TextField("Notes", text: Binding(
                        get: { component.inspectionNotes ?? "" },
                        set: { component.inspectionNotes = $0.isEmpty ? nil : $0 }
                    ), axis: .vertical)
                    .lineLimit(3...6)
                }
            }
            .navigationTitle(component.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        component.modifiedAt = Date()
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        RiggingView()
    }
    .modelContainer(for: RiggingComponent.self)
}
