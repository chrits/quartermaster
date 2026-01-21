import SwiftUI
import SwiftData

@MainActor
@Observable
final class DocumentsViewModel {
    var showingAddDocument = false
    var selectedDocument: Document?

    func addDocument(
        name: String,
        type: DocumentType,
        in context: ModelContext
    ) {
        let document = Document(name: name, documentType: type)
        context.insert(document)
        showingAddDocument = false
    }

    func deleteDocument(_ document: Document) {
        document.deletedAt = Date()
        document.modifiedAt = Date()
    }

    func scheduleNotifications(for document: Document) async {
        guard let expiryDate = document.expiryDate else { return }

        await NotificationService.shared.scheduleExpiryNotification(
            for: document.name,
            expiryDate: expiryDate,
            reminderDays: document.reminderDays
        )
    }
}
