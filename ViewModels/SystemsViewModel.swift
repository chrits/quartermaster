import SwiftUI
import SwiftData

@MainActor
@Observable
final class SystemsViewModel {
    var showingAddSafetyEquipment = false
    var showingAddRigging = false
    var showingAddThruHull = false

    var selectedEquipment: SafetyEquipment?
    var selectedRigging: RiggingComponent?
    var selectedThruHull: ThruHull?

    func addSafetyEquipment(name: String, type: SafetyEquipmentType, in context: ModelContext) {
        let equipment = SafetyEquipment(name: name, equipmentType: type)
        context.insert(equipment)
        showingAddSafetyEquipment = false
    }

    func addRiggingComponent(name: String, type: RiggingComponentType, in context: ModelContext) {
        let component = RiggingComponent(name: name, componentType: type)
        context.insert(component)
        showingAddRigging = false
    }

    func addThruHull(name: String, purpose: String, in context: ModelContext) {
        let thruHull = ThruHull(name: name, purpose: purpose)
        context.insert(thruHull)
        showingAddThruHull = false
    }

    func deleteEquipment(_ equipment: SafetyEquipment) {
        equipment.deletedAt = Date()
        equipment.modifiedAt = Date()
    }

    func deleteRigging(_ component: RiggingComponent) {
        component.deletedAt = Date()
        component.modifiedAt = Date()
    }

    func deleteThruHull(_ thruHull: ThruHull) {
        thruHull.deletedAt = Date()
        thruHull.modifiedAt = Date()
    }
}
