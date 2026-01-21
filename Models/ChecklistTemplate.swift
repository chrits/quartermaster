import Foundation
import SwiftData

@Model
final class ChecklistTemplate: SyncableModel {
    var id: UUID = UUID()
    var name: String = ""
    var category: ChecklistCategory = .custom
    var isBuiltIn: Bool = false
    var sortOrder: Int = 0
    var createdAt: Date = Date()
    var modifiedAt: Date = Date()
    var deletedAt: Date?

    @Relationship(deleteRule: .cascade)
    var items: [ChecklistTemplateItem] = []

    @Relationship(inverse: \ChecklistInstance.template)
    var instances: [ChecklistInstance] = []

    init(
        name: String,
        category: ChecklistCategory,
        items: [ChecklistTemplateItem] = [],
        isBuiltIn: Bool = false
    ) {
        self.id = UUID()
        self.name = name
        self.category = category
        self.items = items
        self.isBuiltIn = isBuiltIn
        self.sortOrder = 0
        self.createdAt = Date()
        self.modifiedAt = Date()
        self.deletedAt = nil
    }
}
