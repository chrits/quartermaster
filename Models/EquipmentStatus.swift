import SwiftUI

/// Status for equipment, documents, and other tracked items
enum EquipmentStatus: String, Codable {
    case ok = "OK"
    case dueSoon = "Due Soon"
    case overdue = "Overdue"

    var color: Color {
        switch self {
        case .ok: .statusOK
        case .dueSoon: .statusDueSoon
        case .overdue: .statusOverdue
        }
    }

    var systemImage: String {
        switch self {
        case .ok: "checkmark.circle.fill"
        case .dueSoon: "exclamationmark.circle.fill"
        case .overdue: "xmark.circle.fill"
        }
    }
}
