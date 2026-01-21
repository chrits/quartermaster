import Testing
@testable import Quartermaster

@Suite("Quartermaster Tests")
struct QuartermasterTests {
    @Test("Equipment status calculation - OK")
    func equipmentStatusOK() async throws {
        let equipment = SafetyEquipment(name: "Test", equipmentType: .fireExtinguisher)
        equipment.expiryDate = Calendar.current.date(byAdding: .month, value: 6, to: Date())

        #expect(equipment.status == .ok)
    }

    @Test("Equipment status calculation - Due Soon")
    func equipmentStatusDueSoon() async throws {
        let equipment = SafetyEquipment(name: "Test", equipmentType: .fireExtinguisher)
        equipment.expiryDate = Calendar.current.date(byAdding: .day, value: 15, to: Date())

        #expect(equipment.status == .dueSoon)
    }

    @Test("Equipment status calculation - Overdue")
    func equipmentStatusOverdue() async throws {
        let equipment = SafetyEquipment(name: "Test", equipmentType: .fireExtinguisher)
        equipment.expiryDate = Calendar.current.date(byAdding: .day, value: -5, to: Date())

        #expect(equipment.status == .overdue)
    }

    @Test("Document status calculation")
    func documentStatus() async throws {
        let document = Document(name: "Test", documentType: .insurance)
        document.expiryDate = Calendar.current.date(byAdding: .day, value: -1, to: Date())

        #expect(document.status == .overdue)
    }

    @Test("Checklist completion percentage")
    func checklistCompletionPercentage() async throws {
        let template = ChecklistTemplate(name: "Test", category: .preDeparture)
        let item1 = ChecklistTemplateItem(text: "Item 1", sortOrder: 0)
        let item2 = ChecklistTemplateItem(text: "Item 2", sortOrder: 1)
        template.items = [item1, item2]

        let instance = ChecklistInstance(template: template)

        #expect(instance.completionPercentage == 0.0)

        instance.items[0].isCompleted = true
        #expect(instance.completionPercentage == 0.5)

        instance.items[1].isCompleted = true
        #expect(instance.completionPercentage == 1.0)
    }

    @Test("Voyage duration calculation")
    func voyageDuration() async throws {
        let departure = Date()
        let voyage = Voyage(departurePort: "San Francisco", departureDate: departure)

        #expect(voyage.isComplete == false)
        #expect(voyage.duration == nil)

        voyage.arrivalPort = "Half Moon Bay"
        voyage.arrivalDate = departure.addingTimeInterval(3600 * 5) // 5 hours later

        #expect(voyage.isComplete == true)
        #expect(voyage.duration == 3600 * 5)
    }
}
