import Foundation
import SwiftData

@Model
final class Document: SyncableModel {
    var id: UUID = UUID()
    var name: String = ""
    var documentType: DocumentType = .other
    var issuer: String?
    var documentNumber: String?
    var issueDate: Date?
    var expiryDate: Date?
    var reminderDays: [Int] = [30, 7]
    var notes: String?
    var attachmentData: Data?
    var attachmentFilename: String?
    var createdAt: Date = Date()
    var modifiedAt: Date = Date()
    var deletedAt: Date?

    var status: EquipmentStatus {
        guard let expiry = expiryDate else { return .ok }
        let now = Date()

        if expiry < now {
            return .overdue
        }

        let thirtyDaysFromNow = Calendar.current.date(byAdding: .day, value: 30, to: now) ?? now
        if expiry < thirtyDaysFromNow {
            return .dueSoon
        }

        return .ok
    }

    init(name: String, documentType: DocumentType) {
        self.id = UUID()
        self.name = name
        self.documentType = documentType
        self.reminderDays = [30, 7]
        self.createdAt = Date()
        self.modifiedAt = Date()
        self.deletedAt = nil
    }
}

enum DocumentType: String, Codable, CaseIterable, Identifiable {
    case stateRegistration = "State Registration"
    case uscgDocumentation = "USCG Documentation"
    case insurance = "Insurance"
    case radioLicense = "FCC Radio License"
    case operatorLicense = "Operator License"
    case safetyCertificate = "Safety Certificate"
    case other = "Other"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .stateRegistration: "flag"
        case .uscgDocumentation: "doc.badge.gearshape"
        case .insurance: "shield"
        case .radioLicense: "radio"
        case .operatorLicense: "person.text.rectangle"
        case .safetyCertificate: "checkmark.seal"
        case .other: "doc"
        }
    }
}
