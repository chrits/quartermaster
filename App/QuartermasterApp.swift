import SwiftUI
import SwiftData

@main
struct QuartermasterApp: App {
    var sharedModelContainer: ModelContainer = {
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
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
