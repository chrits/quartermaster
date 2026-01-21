import Foundation
import SwiftData

@MainActor
enum PreviewData {
    static var container: ModelContainer {
        let schema = Schema([
            ChecklistTemplate.self,
            ChecklistTemplateItem.self,
            ChecklistInstance.self,
            ChecklistInstanceItem.self,
            SafetyEquipment.self,
            Document.self,
            RiggingComponent.self,
            ThruHull.self,
            Voyage.self,
        ])

        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)

        do {
            let container = try ModelContainer(for: schema, configurations: [configuration])
            populateSampleData(in: container.mainContext)
            return container
        } catch {
            fatalError("Failed to create preview container: \(error)")
        }
    }

    static func populateSampleData(in context: ModelContext) {
        // Sample Safety Equipment
        let fireExtinguisher = SafetyEquipment(name: "Galley Fire Extinguisher", equipmentType: .fireExtinguisher)
        fireExtinguisher.location = "Galley"
        fireExtinguisher.expiryDate = Calendar.current.date(byAdding: .day, value: -10, to: Date())
        context.insert(fireExtinguisher)

        let flares = SafetyEquipment(name: "Offshore Flare Kit", equipmentType: .flares)
        flares.location = "Nav Station"
        flares.expiryDate = Calendar.current.date(byAdding: .day, value: 25, to: Date())
        context.insert(flares)

        let epirb = SafetyEquipment(name: "ACR GlobalFix V4", equipmentType: .epirb)
        epirb.manufacturer = "ACR"
        epirb.model = "GlobalFix V4"
        epirb.location = "Companionway"
        epirb.expiryDate = Calendar.current.date(byAdding: .month, value: 18, to: Date())
        context.insert(epirb)

        let lifeRaft = SafetyEquipment(name: "Winslow 6-Person", equipmentType: .lifeRaft)
        lifeRaft.manufacturer = "Winslow"
        lifeRaft.nextServiceDate = Calendar.current.date(byAdding: .month, value: 2, to: Date())
        context.insert(lifeRaft)

        // Sample Documents
        let registration = Document(name: "California Registration", documentType: .stateRegistration)
        registration.issuer = "California DMV"
        registration.documentNumber = "CF 1234 AB"
        registration.expiryDate = Calendar.current.date(byAdding: .day, value: 45, to: Date())
        context.insert(registration)

        let insurance = Document(name: "BoatUS Insurance", documentType: .insurance)
        insurance.issuer = "BoatUS"
        insurance.expiryDate = Calendar.current.date(byAdding: .month, value: 8, to: Date())
        context.insert(insurance)

        // Sample Rigging
        let forestay = RiggingComponent(name: "Forestay", componentType: .forestay)
        forestay.material = "1x19 Stainless"
        forestay.installDate = Calendar.current.date(byAdding: .year, value: -5, to: Date())
        forestay.nextInspectionDate = Calendar.current.date(byAdding: .month, value: 1, to: Date())
        context.insert(forestay)

        let mainHalyard = RiggingComponent(name: "Main Halyard", componentType: .halyard)
        mainHalyard.material = "Dyneema"
        mainHalyard.condition = .fair
        context.insert(mainHalyard)

        // Sample Thru-Hulls
        let headIntake = ThruHull(name: "Head Seawater Intake", purpose: "Head")
        headIntake.hullSection = .forward
        headIntake.side = .port
        headIntake.material = .bronze
        headIntake.isDoubleClamped = true
        context.insert(headIntake)

        let engineIntake = ThruHull(name: "Engine Raw Water", purpose: "Engine cooling")
        engineIntake.hullSection = .midship
        engineIntake.side = .starboard
        engineIntake.material = .bronze
        context.insert(engineIntake)

        // Sample Voyage
        let voyage = Voyage(
            departurePort: "San Francisco",
            departureDate: Calendar.current.date(byAdding: .day, value: -5, to: Date()) ?? Date()
        )
        voyage.arrivalPort = "Half Moon Bay"
        voyage.arrivalDate = Calendar.current.date(byAdding: .day, value: -5, to: Date())
        voyage.distanceNM = 28.5
        voyage.engineHoursStart = 1250.0
        voyage.engineHoursEnd = 1254.5
        voyage.fuelConsumed = 3.2
        context.insert(voyage)

        // Sample Checklist Template
        let template = ChecklistTemplate(
            name: "Pre-Departure (Coastal)",
            category: .preDeparture,
            items: [],
            isBuiltIn: true
        )

        let items = [
            ("Weather forecast reviewed", "Weather & Planning"),
            ("Tides and currents checked", "Weather & Planning"),
            ("Float plan filed", "Weather & Planning"),
            ("Standing rigging check", "Deck Walkabout"),
            ("Running rigging check", "Deck Walkabout"),
            ("Bilge dry, pumps tested", "Below Decks"),
            ("Fuel level checked", "Below Decks"),
            ("PFDs accessible", "Safety Equipment"),
            ("VHF radio tested", "Safety Equipment"),
        ]

        for (index, (text, section)) in items.enumerated() {
            let item = ChecklistTemplateItem(
                text: text,
                section: section,
                itemType: .check,
                sortOrder: index
            )
            template.items.append(item)
        }

        context.insert(template)
    }
}
