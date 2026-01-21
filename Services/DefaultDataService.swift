import Foundation
import SwiftData

actor DefaultDataService {
    static let shared = DefaultDataService()

    private init() {}

    struct ChecklistData: Codable {
        let checklists: [ChecklistTemplateData]
    }

    struct ChecklistTemplateData: Codable {
        let name: String
        let category: String
        let items: [ChecklistItemData]
    }

    struct ChecklistItemData: Codable {
        let text: String
        let section: String?
    }

    @MainActor
    func seedDefaultChecklists(in context: ModelContext) throws {
        let descriptor = FetchDescriptor<ChecklistTemplate>(
            predicate: #Predicate { $0.isBuiltIn == true }
        )
        let existingCount = try context.fetchCount(descriptor)

        guard existingCount == 0 else {
            return
        }

        guard let url = Bundle.main.url(forResource: "DefaultChecklists", withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            return
        }

        let decoder = JSONDecoder()
        let checklistData = try decoder.decode(ChecklistData.self, from: data)

        for (index, templateData) in checklistData.checklists.enumerated() {
            let category = ChecklistCategory(rawValue: templateData.category) ?? .custom

            let template = ChecklistTemplate(
                name: templateData.name,
                category: category,
                items: [],
                isBuiltIn: true
            )
            template.sortOrder = index

            for (itemIndex, itemData) in templateData.items.enumerated() {
                let item = ChecklistTemplateItem(
                    text: itemData.text,
                    section: itemData.section,
                    itemType: .check,
                    sortOrder: itemIndex
                )
                template.items.append(item)
            }

            context.insert(template)
        }
    }
}
