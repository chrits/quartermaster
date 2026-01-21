import Foundation
import SwiftData

@Model
final class ChecklistTemplateItem {
    var id: UUID = UUID()
    var text: String = ""
    var section: String?
    var itemType: ChecklistItemType = .check
    var sortOrder: Int = 0

    @Relationship(inverse: \ChecklistTemplate.items)
    var template: ChecklistTemplate?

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
        self.sortOrder = sortOrder
    }
}
