import SwiftUI

struct VoyageDetailView: View {
    @Bindable var voyage: Voyage
    @Environment(\.dismiss) private var dismiss
    @State private var showingCompleteSheet = false

    var body: some View {
        List {
            Section("Route") {
                LabeledContent("Departure", value: voyage.departurePort)
                LabeledContent("Departure Date", value: voyage.departureDate.formatted(date: .abbreviated, time: .shortened))

                if let arrivalPort = voyage.arrivalPort {
                    LabeledContent("Arrival", value: arrivalPort)
                }

                if let arrivalDate = voyage.arrivalDate {
                    LabeledContent("Arrival Date", value: arrivalDate.formatted(date: .abbreviated, time: .shortened))
                }

                if let duration = voyage.duration {
                    LabeledContent("Duration", value: formatDuration(duration))
                }
            }

            Section("Statistics") {
                if let distance = voyage.distanceNM {
                    LabeledContent("Distance") {
                        Text(distance, format: .number.precision(.fractionLength(1)))
                        + Text(" nm")
                    }
                }

                if let engineHours = voyage.engineHoursConsumed {
                    LabeledContent("Engine Hours") {
                        Text(engineHours, format: .number.precision(.fractionLength(1)))
                        + Text(" hrs")
                    }
                }

                if let fuel = voyage.fuelConsumed {
                    LabeledContent("Fuel Consumed") {
                        Text(fuel, format: .number.precision(.fractionLength(1)))
                        + Text(" gal")
                    }
                }

                if let water = voyage.waterConsumed {
                    LabeledContent("Water Consumed") {
                        Text(water, format: .number.precision(.fractionLength(1)))
                        + Text(" gal")
                    }
                }
            }

            if let weather = voyage.weatherSummary, !weather.isEmpty {
                Section("Weather") {
                    Text(weather)
                }
            }

            if let seaState = voyage.seaState, !seaState.isEmpty {
                Section("Sea State") {
                    Text(seaState)
                }
            }

            if let notes = voyage.notes, !notes.isEmpty {
                Section("Notes") {
                    Text(notes)
                }
            }

            if !voyage.linkedChecklists.isEmpty {
                Section("Linked Checklists") {
                    ForEach(voyage.linkedChecklists) { checklist in
                        HStack {
                            Image(systemName: checklist.isComplete ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(checklist.isComplete ? Color.statusOK : Color.textSecondary)

                            Text(checklist.templateName)
                                .font(.bodyRegular)

                            Spacer()

                            Text(checklist.startedAt.formatted(date: .abbreviated, time: .omitted))
                                .font(.captionRegular)
                                .foregroundStyle(Color.textSecondary)
                        }
                    }
                }
            }
        }
        .navigationTitle(voyage.isComplete ? "\(voyage.departurePort) → \(voyage.arrivalPort ?? "")" : "Voyage in Progress")
        .toolbar {
            if !voyage.isComplete {
                ToolbarItem(placement: .primaryAction) {
                    Button("Complete") {
                        showingCompleteSheet = true
                    }
                }
            }
        }
        .sheet(isPresented: $showingCompleteSheet) {
            CompleteVoyageSheet(voyage: voyage)
        }
    }

    private func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration / 3600)
        let minutes = Int((duration.truncatingRemainder(dividingBy: 3600)) / 60)

        if hours > 24 {
            let days = hours / 24
            let remainingHours = hours % 24
            return "\(days)d \(remainingHours)h"
        } else {
            return "\(hours)h \(minutes)m"
        }
    }
}

// MARK: - Complete Voyage Sheet

private struct CompleteVoyageSheet: View {
    @Bindable var voyage: Voyage
    @Environment(\.dismiss) private var dismiss

    @State private var arrivalPort = ""
    @State private var arrivalDate = Date()
    @State private var distanceNM = ""
    @State private var engineHoursEnd = ""
    @State private var fuelConsumed = ""
    @State private var waterConsumed = ""
    @State private var weatherSummary = ""
    @State private var seaState = ""
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Arrival") {
                    TextField("Arrival Port", text: $arrivalPort)

                    DatePicker("Arrival Date", selection: $arrivalDate)
                }

                Section("Statistics") {
                    TextField("Distance (nm)", text: $distanceNM)
                        .keyboardType(.decimalPad)

                    TextField("Engine Hours End", text: $engineHoursEnd)
                        .keyboardType(.decimalPad)

                    TextField("Fuel Consumed (gal)", text: $fuelConsumed)
                        .keyboardType(.decimalPad)

                    TextField("Water Consumed (gal)", text: $waterConsumed)
                        .keyboardType(.decimalPad)
                }

                Section("Conditions") {
                    TextField("Weather Summary", text: $weatherSummary, axis: .vertical)
                        .lineLimit(2...4)

                    TextField("Sea State", text: $seaState)
                }

                Section("Notes") {
                    TextField("Notes", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("Complete Voyage")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Complete") {
                        completeVoyage()
                        dismiss()
                    }
                    .disabled(arrivalPort.isEmpty)
                }
            }
        }
    }

    private func completeVoyage() {
        voyage.arrivalPort = arrivalPort
        voyage.arrivalDate = arrivalDate
        voyage.distanceNM = Double(distanceNM)
        voyage.engineHoursEnd = Double(engineHoursEnd)
        voyage.fuelConsumed = Double(fuelConsumed)
        voyage.waterConsumed = Double(waterConsumed)
        voyage.weatherSummary = weatherSummary.isEmpty ? nil : weatherSummary
        voyage.seaState = seaState.isEmpty ? nil : seaState
        voyage.notes = notes.isEmpty ? nil : notes
        voyage.modifiedAt = Date()
    }
}
