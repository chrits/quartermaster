import Foundation
import SwiftData

@Model
final class Voyage: SyncableModel {
    var id: UUID = UUID()
    var departurePort: String = ""
    var departureDate: Date = Date()
    var arrivalPort: String?
    var arrivalDate: Date?
    var distanceNM: Double?
    var engineHoursStart: Double?
    var engineHoursEnd: Double?
    var fuelConsumed: Double?
    var waterConsumed: Double?
    var weatherSummary: String?
    var seaState: String?
    var notes: String?
    var createdAt: Date = Date()
    var modifiedAt: Date = Date()
    var deletedAt: Date?

    @Relationship(deleteRule: .nullify)
    var linkedChecklists: [ChecklistInstance] = []

    var engineHoursConsumed: Double? {
        guard let start = engineHoursStart, let end = engineHoursEnd else { return nil }
        return end - start
    }

    var isComplete: Bool {
        arrivalDate != nil
    }

    var duration: TimeInterval? {
        guard let arrival = arrivalDate else { return nil }
        return arrival.timeIntervalSince(departureDate)
    }

    init(departurePort: String, departureDate: Date) {
        self.id = UUID()
        self.departurePort = departurePort
        self.departureDate = departureDate
        self.linkedChecklists = []
        self.createdAt = Date()
        self.modifiedAt = Date()
        self.deletedAt = nil
    }
}
