import SwiftUI
import SwiftData

struct DocumentsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(
        filter: #Predicate<Document> { $0.deletedAt == nil },
        sort: \Document.name
    ) private var documents: [Document]

    @State private var viewModel = DocumentsViewModel()

    private var groupedByType: [(type: DocumentType, items: [Document])] {
        let grouped = Dictionary(grouping: documents) { $0.documentType }
        return DocumentType.allCases.compactMap { type in
            guard let items = grouped[type], !items.isEmpty else { return nil }
            return (type: type, items: items)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                if documents.isEmpty {
                    ContentUnavailableView(
                        "No Documents",
                        systemImage: "doc.text",
                        description: Text("Add your boat documents to track expiration dates")
                    )
                } else {
                    ForEach(groupedByType, id: \.type) { group in
                        Section(group.type.rawValue) {
                            ForEach(group.items) { document in
                                Button {
                                    viewModel.selectedDocument = document
                                } label: {
                                    DocumentRow(document: document)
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
            .navigationTitle("Documents")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Add", systemImage: "plus") {
                        viewModel.showingAddDocument = true
                    }
                }
            }
            .sheet(isPresented: $viewModel.showingAddDocument) {
                NewDocumentView()
            }
            .sheet(item: $viewModel.selectedDocument) { document in
                DocumentDetailView(document: document)
            }
        }
    }
}

// MARK: - Document Row

private struct DocumentRow: View {
    let document: Document

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(systemName: document.documentType.systemImage)
                .font(.title3)
                .foregroundStyle(document.status.color)
                .frame(width: 32)

            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(document.name)
                    .font(.bodyMedium)
                    .foregroundStyle(Color.textPrimary)

                if let issuer = document.issuer {
                    Text(issuer)
                        .font(.captionRegular)
                        .foregroundStyle(Color.textSecondary)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: Theme.Spacing.xxs) {
                StatusBadge(status: document.status)

                if let expiry = document.expiryDate {
                    Text(expiry.formatted(date: .abbreviated, time: .omitted))
                        .font(.captionRegular)
                        .foregroundStyle(Color.textSecondary)
                }
            }
        }
        .padding(.vertical, Theme.Spacing.xxs)
    }
}

#Preview {
    DocumentsView()
        .modelContainer(for: Document.self)
}
