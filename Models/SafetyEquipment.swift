import Foundation
import SwiftData
import SwiftUI

@Model
final class SafetyEquipment: SyncableModel {
    var id: UUID = UUID()
    var name: String = ""
    var equipmentType: SafetyEquipmentType = .other
    var manufacturer: String?
    var model: String?
    var serialNumber: String?
    var purchaseDate: Date?
    var expiryDate: Date?
    var lastServiceDate: Date?
    var nextServiceDate: Date?
    var serviceIntervalMonths: Int?
    var location: String?
    var notes: String?
    var photos: [Data] = []
    var createdAt: Date = Date()
    var modifiedAt: Date = Date()
    var deletedAt: Date?

    var status: EquipmentStatus {
        let now = Date()

        if let expiry = expiryDate, expiry < now {
            return .overdue
        }
        if let nextService = nextServiceDate, nextService < now {
            return .overdue
        }

        let thirtyDaysFromNow = Calendar.current.date(byAdding: .day, value: 30, to: now) ?? now

        if let expiry = expiryDate, expiry < thirtyDaysFromNow {
            return .dueSoon
        }
        if let nextService = nextServiceDate, nextService < thirtyDaysFromNow {
            return .dueSoon
        }

        return .ok
    }

    init(name: String, equipmentType: SafetyEquipmentType) {
        self.id = UUID()
        self.name = name
        self.equipmentType = equipmentType
        self.photos = []
        self.createdAt = Date()
        self.modifiedAt = Date()
        self.deletedAt = nil
    }
}

enum SafetyEquipmentType: String, Codable, CaseIterable, Identifiable {
    case fireExtinguisher = "Fire Extinguisher"
    case flares = "Flares"
    case lifeRaft = "Life Raft"
    case epirb = "EPIRB"
    case plb = "PLB"
    case pfd = "PFD"
    case harness = "Harness/Tether"
    case firstAidKit = "First Aid Kit"
    case throwableDevice = "Throwable Device"
    case other = "Other"

    var id: String { rawValue }

    var defaultServiceIntervalMonths: Int? {
        switch self {
        case .fireExtinguisher: 12
        case .flares: 42
        case .lifeRaft: 12
        case .epirb: 24
        case .plb: 24
        case .pfd: 12
        case .harness: 12
        case .firstAidKit: 12
        case .throwableDevice: nil
        case .other: nil
        }
    }

    var systemImage: String {
        switch self {
        case .fireExtinguisher: "flame"
        case .flares: "light.max"
        case .lifeRaft: "lifepreserver"
        case .epirb: "antenna.radiowaves.left.and.right"
        case .plb: "personalhotspot"
        case .pfd: "figure.pool.swim"
        case .harness: "link"
        case .firstAidKit: "cross.case"
        case .throwableDevice: "circle.dashed"
        case .other: "questionmark.circle"
        }
    }
}
