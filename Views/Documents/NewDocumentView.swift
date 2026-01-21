import SwiftUI
import SwiftData

struct NewDocumentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var selectedType: DocumentType = .stateRegistration
    @State private var issuer = ""
    @State private var documentNumber = ""
    @State private var expiryDate = Date()
    @State private var hasExpiry = true

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Name", text: $name)

                    Picker("Type", selection: $selectedType) {
                        ForEach(DocumentType.allCases) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                }

                Section {
                    TextField("Issuer", text: $issuer)
                    TextField("Document Number", text: $documentNumber)
                }

                Section {
                    Toggle("Has Expiry Date", isOn: $hasExpiry)

                    if hasExpiry {
                        DatePicker("Expiry Date", selection: $expiryDate, displayedComponents: .date)
                    }
                }
            }
            .navigationTitle("Add Document")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        createDocument()
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }

    private func createDocument() {
        let document = Document(name: name, documentType: selectedType)
        document.issuer = issuer.isEmpty ? nil : issuer
        document.documentNumber = documentNumber.isEmpty ? nil : documentNumber
        document.expiryDate = hasExpiry ? expiryDate : nil
        modelContext.insert(document)
    }
}

#Preview {
    NewDocumentView()
        .modelContainer(for: Document.self)
}
