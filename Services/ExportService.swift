import Foundation

actor ExportService {
    static let shared = ExportService()

    private init() {}

    func exportToJSON<T: Encodable>(_ data: T, filename: String) throws -> URL {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

        let jsonData = try encoder.encode(data)

        let tempDir = FileManager.default.temporaryDirectory
        let fileURL = tempDir.appending(path: "\(filename).json")

        try jsonData.write(to: fileURL)

        return fileURL
    }

    func createBackup(
        safetyEquipment: [SafetyEquipmentExport],
        documents: [DocumentExport],
        checklists: [ChecklistExport]
    ) throws -> URL {
        let backup = QuartermasterBackup(
            exportDate: Date(),
            safetyEquipment: safetyEquipment,
            documents: documents,
            checklists: checklists
        )

        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd_HHmmss"
        let filename = "quartermaster_backup_\(dateFormatter.string(from: Date()))"

        return try exportToJSON(backup, filename: filename)
    }
}

// MARK: - Export Models

struct QuartermasterBackup: Codable {
    let exportDate: Date
    let safetyEquipment: [SafetyEquipmentExport]
    let documents: [DocumentExport]
    let checklists: [ChecklistExport]
}

struct SafetyEquipmentExport: Codable {
    let id: UUID
    let name: String
    let equipmentType: String
    let manufacturer: String?
    let model: String?
    let serialNumber: String?
    let purchaseDate: Date?
    let expiryDate: Date?
    let lastServiceDate: Date?
    let nextServiceDate: Date?
    let serviceIntervalMonths: Int?
    let location: String?
    let notes: String?
}

struct DocumentExport: Codable {
    let id: UUID
    let name: String
    let documentType: String
    let issuer: String?
    let documentNumber: String?
    let issueDate: Date?
    let expiryDate: Date?
    let notes: String?
}

struct ChecklistExport: Codable {
    let id: UUID
    let templateName: String
    let startedAt: Date
    let completedAt: Date?
    let completedWithExceptions: Bool
    let exceptionNotes: String?
    let items: [ChecklistItemExport]
}

struct ChecklistItemExport: Codable {
    let text: String
    let section: String?
    let isCompleted: Bool
    let completedAt: Date?
    let value: String?
    let skipped: Bool
    let skipReason: String?
}

// MARK: - Model Extensions for Export

extension SafetyEquipment {
    var exportModel: SafetyEquipmentExport {
        SafetyEquipmentExport(
            id: id,
            name: name,
            equipmentType: equipmentType.rawValue,
            manufacturer: manufacturer,
            model: model,
            serialNumber: serialNumber,
            purchaseDate: purchaseDate,
            expiryDate: expiryDate,
            lastServiceDate: lastServiceDate,
            nextServiceDate: nextServiceDate,
            serviceIntervalMonths: serviceIntervalMonths,
            location: location,
            notes: notes
        )
    }
}

extension Document {
    var exportModel: DocumentExport {
        DocumentExport(
            id: id,
            name: name,
            documentType: documentType.rawValue,
            issuer: issuer,
            documentNumber: documentNumber,
            issueDate: issueDate,
            expiryDate: expiryDate,
            notes: notes
        )
    }
}

extension ChecklistInstance {
    var exportModel: ChecklistExport {
        ChecklistExport(
            id: id,
            templateName: templateName,
            startedAt: startedAt,
            completedAt: completedAt,
            completedWithExceptions: completedWithExceptions,
            exceptionNotes: exceptionNotes,
            items: items.map { item in
                ChecklistItemExport(
                    text: item.text,
                    section: item.section,
                    isCompleted: item.isCompleted,
                    completedAt: item.completedAt,
                    value: item.value,
                    skipped: item.skipped,
                    skipReason: item.skipReason
                )
            }
        )
    }
}
