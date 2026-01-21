import Foundation
import SwiftData

/// Protocol for models that support offline-first sync
protocol SyncableModel {
    var id: UUID { get }
    var createdAt: Date { get }
    var modifiedAt: Date { get set }
    var deletedAt: Date? { get set }
}
