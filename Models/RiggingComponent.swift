import Foundation
import SwiftData

@Model
final class RiggingComponent: SyncableModel {
    var id: UUID = UUID()
    var name: String = ""
    var componentType: RiggingComponentType = .other
    var material: String?
    var manufacturer: String?
    var installDate: Date?
    var expectedLifespanYears: Int?
    var lastInspectionDate: Date?
    var nextInspectionDate: Date?
    var inspectionNotes: String?
    var condition: ComponentCondition = .good
    var photos: [Data] = []
    var createdAt: Date = Date()
    var modifiedAt: Date = Date()
    var deletedAt: Date?

    var status: EquipmentStatus {
        guard let nextInspection = nextInspectionDate else { return .ok }
        let now = Date()

        if nextInspection < now {
            return .overdue
        }

        let thirtyDaysFromNow = Calendar.current.date(byAdding: .day, value: 30, to: now) ?? now
        if nextInspection < thirtyDaysFromNow {
            return .dueSoon
        }

        return .ok
    }

    init(name: String, componentType: RiggingComponentType) {
        self.id = UUID()
        self.name = name
        self.componentType = componentType
        self.condition = .good
        self.photos = []
        self.createdAt = Date()
        self.modifiedAt = Date()
        self.deletedAt = nil
    }
}

enum RiggingComponentType: String, Codable, CaseIterable, Identifiable {
    case forestay = "Forestay"
    case backstay = "Backstay"
    case upperShroud = "Upper Shroud"
    case lowerShroud = "Lower Shroud"
    case chainplate = "Chainplate"
    case turnbuckle = "Turnbuckle"
    case toggle = "Toggle"
    case spreader = "Spreader"
    case masthead = "Masthead Fitting"
    case halyard = "Halyard"
    case sheet = "Sheet"
    case reefLine = "Reef Line"
    case other = "Other"

    var id: String { rawValue }

    var isStanding: Bool {
        switch self {
        case .forestay, .backstay, .upperShroud, .lowerShroud,
             .chainplate, .turnbuckle, .toggle, .spreader, .masthead:
            true
        default:
            false
        }
    }

    var systemImage: String {
        switch self {
        case .forestay, .backstay: "arrow.up.and.down"
        case .upperShroud, .lowerShroud: "arrow.left.and.right"
        case .chainplate: "rectangle.portrait"
        case .turnbuckle: "arrow.up.arrow.down"
        case .toggle: "link"
        case .spreader: "arrow.left.arrow.right"
        case .masthead: "scope"
        case .halyard, .sheet, .reefLine: "line.diagonal"
        case .other: "questionmark.circle"
        }
    }
}

enum ComponentCondition: String, Codable, CaseIterable, Identifiable {
    case new = "New"
    case good = "Good"
    case fair = "Fair"
    case poor = "Poor"
    case replace = "Needs Replacement"

    var id: String { rawValue }
}
