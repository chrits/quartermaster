import Foundation
import SwiftData

@Model
final class ChecklistInstanceItem {
    var id: UUID = UUID()
    var text: String = ""
    var section: String?
    var itemType: ChecklistItemType = .check
    var isCompleted: Bool = false
    var completedAt: Date?
    var value: String?
    var skipped: Bool = false
    var skipReason: String?
    var sortOrder: Int = 0

    @Relationship(inverse: \ChecklistInstance.items)
    var instance: ChecklistInstance?

    init(templateItem: ChecklistTemplateItem) {
        self.id = UUID()
        self.text = templateItem.text
        self.section = templateItem.section
        self.itemType = templateItem.itemType
        self.isCompleted = false
        self.completedAt = nil
        self.value = nil
        self.skipped = false
        self.skipReason = nil
        self.sortOrder = templateItem.sortOrder
    }

    init(
        text: String,
        section: String? = nil,
        itemType: ChecklistItemType = .check,
        sortOrder: Int = 0
    ) {
        self.id = UUID()
        self.text = text
        self.section = section
        self.itemType = itemType
        self.isCompleted = false
        self.sortOrder = sortOrder
    }
}
