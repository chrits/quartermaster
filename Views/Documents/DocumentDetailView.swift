import SwiftUI

struct DocumentDetailView: View {
    @Bindable var document: Document
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("General") {
                    TextField("Name", text: $document.name)

                    Picker("Type", selection: $document.documentType) {
                        ForEach(DocumentType.allCases) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }

                    TextField("Issuer", text: Binding(
                        get: { document.issuer ?? "" },
                        set: { document.issuer = $0.isEmpty ? nil : $0 }
                    ))

                    TextField("Document Number", text: Binding(
                        get: { document.documentNumber ?? "" },
                        set: { document.documentNumber = $0.isEmpty ? nil : $0 }
                    ))
                }

                Section("Dates") {
                    DatePicker(
                        "Issue Date",
                        selection: Binding(
                            get: { document.issueDate ?? Date() },
                            set: { document.issueDate = $0 }
                        ),
                        displayedComponents: .date
                    )

                    DatePicker(
                        "Expiry Date",
                        selection: Binding(
                            get: { document.expiryDate ?? Date() },
                            set: { document.expiryDate = $0 }
                        ),
                        displayedComponents: .date
                    )
                }

                Section {
                    HStack {
                        Text("Status")
                        Spacer()
                        StatusBadge(status: document.status)
                    }

                    if let expiry = document.expiryDate {
                        HStack {
                            Text("Days Until Expiry")
                            Spacer()
                            Text(daysUntilExpiry(expiry))
                                .foregroundStyle(document.status.color)
                        }
                    }
                }

                Section("Notes") {
                    TextField("Notes", text: Binding(
                        get: { document.notes ?? "" },
                        set: { document.notes = $0.isEmpty ? nil : $0 }
                    ), axis: .vertical)
                    .lineLimit(3...6)
                }
            }
            .navigationTitle(document.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        document.modifiedAt = Date()
                        dismiss()
                    }
                }
            }
        }
    }

    private func daysUntilExpiry(_ date: Date) -> String {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: Date(), to: date)

        guard let days = components.day else { return "—" }

        if days < 0 {
            return "\(abs(days)) days overdue"
        } else if days == 0 {
            return "Expires today"
        } else {
            return "\(days) days"
        }
    }
}

#Preview {
    let document = Document(name: "Boat Registration", documentType: .stateRegistration)
    document.expiryDate = Calendar.current.date(byAdding: .day, value: 45, to: Date())

    return DocumentDetailView(document: document)
}
