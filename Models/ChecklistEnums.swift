import Foundation

/// Categories for checklist templates
enum ChecklistCategory: String, Codable, CaseIterable, Identifiable {
    case preDeparture = "Pre-Departure"
    case arrival = "Arrival"
    case commissioning = "Commissioning"
    case decommissioning = "Decommissioning"
    case heavyWeather = "Heavy Weather"
    case crewBriefing = "Crew Briefing"
    case mobDrill = "MOB Drill"
    case custom = "Custom"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .preDeparture: "arrow.right.circle"
        case .arrival: "mappin.circle"
        case .commissioning: "wrench.and.screwdriver"
        case .decommissioning: "moon.zzz"
        case .heavyWeather: "cloud.bolt.rain"
        case .crewBriefing: "person.3"
        case .mobDrill: "lifepreserver"
        case .custom: "list.bullet"
        }
    }
}

/// Types of checklist items
enum ChecklistItemType: String, Codable, CaseIterable {
    case check       // Simple checkbox
    case numeric     // Number entry (e.g., "Battery voltage: ___V")
    case text        // Text entry
    case photo       // Photo capture
}
