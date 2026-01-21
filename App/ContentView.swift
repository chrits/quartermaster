import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            Tab("Dashboard", systemImage: "square.grid.2x2") {
                DashboardView()
            }

            Tab("Checklists", systemImage: "checklist") {
                ChecklistsView()
            }

            Tab("Systems", systemImage: "wrench.and.screwdriver") {
                SystemsView()
            }

            Tab("Voyages", systemImage: "map") {
                VoyagesView()
            }

            Tab("Documents", systemImage: "doc.text") {
                DocumentsView()
            }
        }
        .tint(.brassAccent)
    }
}

#Preview {
    ContentView()
}
