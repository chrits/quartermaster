import Foundation
import SwiftData

@Model
final class ChecklistInstance: SyncableModel {
    var id: UUID = UUID()
    var templateName: String = ""
    var startedAt: Date = Date()
    var completedAt: Date?
    var completedWithExceptions: Bool = false
    var exceptionNotes: String?
    var createdAt: Date = Date()
    var modifiedAt: Date = Date()
    var deletedAt: Date?

    @Relationship
    var template: ChecklistTemplate?

    @Relationship(deleteRule: .cascade)
    var items: [ChecklistInstanceItem] = []

    @Relationship(inverse: \Voyage.linkedChecklists)
    var linkedVoyage: Voyage?

    var isComplete: Bool {
        completedAt != nil
    }

    var completionPercentage: Double {
        guard !items.isEmpty else { return 0 }
        let completed = items.filter { $0.isCompleted || $0.skipped }.count
        return Double(completed) / Double(items.count)
    }

    var pendingItemsCount: Int {
        items.filter { !$0.isCompleted && !$0.skipped }.count
    }

    init(template: ChecklistTemplate) {
        self.id = UUID()
        self.template = template
        self.templateName = template.name
        self.startedAt = Date()
        self.completedAt = nil
        self.completedWithExceptions = false
        self.exceptionNotes = nil
        self.items = template.items.map { ChecklistInstanceItem(templateItem: $0) }
        self.linkedVoyage = nil
        self.createdAt = Date()
        self.modifiedAt = Date()
        self.deletedAt = nil
    }
}
