import SwiftUI
import SwiftData

@MainActor
@Observable
final class ChecklistViewModel {
    var selectedTemplate: ChecklistTemplate?
    var activeInstance: ChecklistInstance?
    var showingTemplateDetail = false
    var showingExecution = false

    func startChecklist(from template: ChecklistTemplate, in context: ModelContext) {
        let instance = ChecklistInstance(template: template)
        context.insert(instance)
        activeInstance = instance
        showingExecution = true
    }

    func completeChecklist(withExceptions: Bool = false, notes: String? = nil) {
        guard let instance = activeInstance else { return }
        instance.completedAt = Date()
        instance.completedWithExceptions = withExceptions
        instance.exceptionNotes = notes
        instance.modifiedAt = Date()
        showingExecution = false
        activeInstance = nil
    }

    func resumeChecklist(_ instance: ChecklistInstance) {
        activeInstance = instance
        showingExecution = true
    }

    func toggleItem(_ item: ChecklistInstanceItem) {
        item.isCompleted.toggle()
        item.completedAt = item.isCompleted ? Date() : nil
        activeInstance?.modifiedAt = Date()
    }

    func skipItem(_ item: ChecklistInstanceItem, reason: String) {
        item.skipped = true
        item.skipReason = reason
        activeInstance?.modifiedAt = Date()
    }
}
