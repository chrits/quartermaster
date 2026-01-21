import SwiftUI
import SwiftData

@MainActor
@Observable
final class VoyagesViewModel {
    var showingNewVoyage = false
    var selectedVoyage: Voyage?

    func createVoyage(
        departurePort: String,
        departureDate: Date,
        in context: ModelContext
    ) -> Voyage {
        let voyage = Voyage(departurePort: departurePort, departureDate: departureDate)
        context.insert(voyage)
        showingNewVoyage = false
        return voyage
    }

    func completeVoyage(
        _ voyage: Voyage,
        arrivalPort: String,
        arrivalDate: Date,
        distanceNM: Double?,
        engineHoursEnd: Double?,
        fuelConsumed: Double?,
        notes: String?
    ) {
        voyage.arrivalPort = arrivalPort
        voyage.arrivalDate = arrivalDate
        voyage.distanceNM = distanceNM
        voyage.engineHoursEnd = engineHoursEnd
        voyage.fuelConsumed = fuelConsumed
        voyage.notes = notes
        voyage.modifiedAt = Date()
    }

    func deleteVoyage(_ voyage: Voyage) {
        voyage.deletedAt = Date()
        voyage.modifiedAt = Date()
    }
}
