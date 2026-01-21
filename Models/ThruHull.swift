import Foundation
import SwiftData

@Model
final class ThruHull: SyncableModel {
    var id: UUID = UUID()
    var name: String = ""
    var purpose: String = ""
    var hullSection: HullSection = .midship
    var side: HullSide = .centerline
    var position: HullPosition = .belowWaterline
    var compartment: String?
    var material: ThruHullMaterial = .bronze
    var installDate: Date?
    var lastExercisedDate: Date?
    var hoseCondition: ComponentCondition = .good
    var isDoubleClamped: Bool = false
    var notes: String?
    var photos: [Data] = []
    var createdAt: Date = Date()
    var modifiedAt: Date = Date()
    var deletedAt: Date?

    init(name: String, purpose: String) {
        self.id = UUID()
        self.name = name
        self.purpose = purpose
        self.hullSection = .midship
        self.side = .centerline
        self.position = .belowWaterline
        self.material = .bronze
        self.hoseCondition = .good
        self.isDoubleClamped = false
        self.photos = []
        self.createdAt = Date()
        self.modifiedAt = Date()
        self.deletedAt = nil
    }
}

enum HullSection: String, Codable, CaseIterable, Identifiable {
    case bow = "Bow"
    case forward = "Forward"
    case midship = "Midship"
    case aft = "Aft"
    case stern = "Stern"
    case transom = "Transom"

    var id: String { rawValue }
}

enum HullSide: String, Codable, CaseIterable, Identifiable {
    case port = "Port"
    case starboard = "Starboard"
    case centerline = "Centerline"

    var id: String { rawValue }
}

enum HullPosition: String, Codable, CaseIterable, Identifiable {
    case aboveWaterline = "Above Waterline"
    case atWaterline = "At Waterline"
    case belowWaterline = "Below Waterline"

    var id: String { rawValue }
}

enum ThruHullMaterial: String, Codable, CaseIterable, Identifiable {
    case bronze = "Bronze"
    case marelon = "Marelon"
    case stainless = "Stainless Steel"
    case other = "Other"

    var id: String { rawValue }
}
