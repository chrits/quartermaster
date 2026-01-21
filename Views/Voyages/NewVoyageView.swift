import SwiftUI
import SwiftData

struct NewVoyageView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var departurePort = ""
    @State private var departureDate = Date()
    @State private var engineHoursStart = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Departure") {
                    TextField("Departure Port", text: $departurePort)

                    DatePicker("Departure Date", selection: $departureDate)

                    TextField("Engine Hours (start)", text: $engineHoursStart)
                        .keyboardType(.decimalPad)
                }
            }
            .navigationTitle("New Voyage")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Start") {
                        createVoyage()
                        dismiss()
                    }
                    .disabled(departurePort.isEmpty)
                }
            }
        }
    }

    private func createVoyage() {
        let voyage = Voyage(departurePort: departurePort, departureDate: departureDate)
        voyage.engineHoursStart = Double(engineHoursStart)
        modelContext.insert(voyage)
    }
}

#Preview {
    NewVoyageView()
        .modelContainer(for: Voyage.self)
}
