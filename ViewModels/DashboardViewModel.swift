import SwiftUI
import SwiftData

@MainActor
@Observable
final class DashboardViewModel {
    var overdueItems: [AttentionItem] = []
    var dueSoonItems: [AttentionItem] = []
    var recentActivity: [ActivityItem] = []

    func refresh(
        safetyEquipment: [SafetyEquipment],
        documents: [Document],
        checklistInstances: [ChecklistInstance]
    ) {
        updateAttentionItems(safetyEquipment: safetyEquipment, documents: documents)
        updateRecentActivity(checklistInstances: checklistInstances, safetyEquipment: safetyEquipment)
    }

    private func updateAttentionItems(
        safetyEquipment: [SafetyEquipment],
        documents: [Document]
    ) {
        var overdue: [AttentionItem] = []
        var dueSoon: [AttentionItem] = []

        for equipment in safetyEquipment where equipment.deletedAt == nil {
            let item = AttentionItem(
                id: equipment.id,
                title: equipment.name,
                subtitle: equipment.equipmentType.rawValue,
                status: equipment.status,
                dueDate: equipment.expiryDate ?? equipment.nextServiceDate,
                type: .safetyEquipment
            )

            switch equipment.status {
            case .overdue:
                overdue.append(item)
            case .dueSoon:
                dueSoon.append(item)
            case .ok:
                break
            }
        }

        for document in documents where document.deletedAt == nil {
            let item = AttentionItem(
                id: document.id,
                title: document.name,
                subtitle: document.documentType.rawValue,
                status: document.status,
                dueDate: document.expiryDate,
                type: .document
            )

            switch document.status {
            case .overdue:
                overdue.append(item)
            case .dueSoon:
                dueSoon.append(item)
            case .ok:
                break
            }
        }

        overdueItems = overdue.sorted { ($0.dueDate ?? .distantFuture) < ($1.dueDate ?? .distantFuture) }
        dueSoonItems = dueSoon.sorted { ($0.dueDate ?? .distantFuture) < ($1.dueDate ?? .distantFuture) }
    }

    private func updateRecentActivity(
        checklistInstances: [ChecklistInstance],
        safetyEquipment: [SafetyEquipment]
    ) {
        var activities: [ActivityItem] = []

        for instance in checklistInstances.prefix(10) where instance.deletedAt == nil {
            if let completedAt = instance.completedAt {
                activities.append(ActivityItem(
                    id: instance.id,
                    title: instance.templateName,
                    subtitle: "Completed",
                    date: completedAt,
                    type: .checklistCompleted
                ))
            } else {
                activities.append(ActivityItem(
                    id: instance.id,
                    title: instance.templateName,
                    subtitle: "In Progress",
                    date: instance.startedAt,
                    type: .checklistStarted
                ))
            }
        }

        for equipment in safetyEquipment where equipment.deletedAt == nil {
            if let serviceDate = equipment.lastServiceDate {
                activities.append(ActivityItem(
                    id: equipment.id,
                    title: equipment.name,
                    subtitle: "Serviced",
                    date: serviceDate,
                    type: .equipmentServiced
                ))
            }
        }

        recentActivity = activities
            .sorted { $0.date > $1.date }
            .prefix(10)
            .map { $0 }
    }
}

// MARK: - Supporting Types

struct AttentionItem: Identifiable {
    let id: UUID
    let title: String
    let subtitle: String
    let status: EquipmentStatus
    let dueDate: Date?
    let type: AttentionItemType
}

enum AttentionItemType {
    case safetyEquipment
    case document
    case rigging
}

struct ActivityItem: Identifiable {
    let id: UUID
    let title: String
    let subtitle: String
    let date: Date
    let type: ActivityType
}

enum ActivityType {
    case checklistCompleted
    case checklistStarted
    case equipmentServiced
    case documentAdded
}
