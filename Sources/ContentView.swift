import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: DataStore
    @State private var passport: Country?
    @State private var destination: Country?
    @State private var purpose: TravelPurpose = .tourism
    @State private var showingPassportPicker = false
    @State private var showingDestinationPicker = false

    private var isSameCountry: Bool {
        guard let p = passport, let d = destination else { return false }
        return p.code == d.code
    }

    private var result: RequirementEntry? {
        guard let p = passport, let d = destination else { return nil }
        return store.lookup(passport: p.code, destination: d.code)
    }

    var body: some View {
        NavigationStack {
            Form {
                if let error = store.loadError {
                    Section {
                        Text(error)
                            .foregroundColor(.red)
                            .font(.footnote)
                    }
                }

                Section("Your passport") {
                    countryRow(selected: passport, placeholder: "Select passport country") {
                        showingPassportPicker = true
                    }
                }

                Section("Destination") {
                    countryRow(selected: destination, placeholder: "Select destination country") {
                        showingDestinationPicker = true
                    }
                }

                Section("Purpose of trip") {
                    Picker("Purpose", selection: $purpose) {
                        ForEach(TravelPurpose.allCases) { p in
                            Label(p.rawValue, systemImage: p.systemImage).tag(p)
                        }
                    }
                    .pickerStyle(.menu)
                }

                if passport != nil && destination != nil {
                    Section("Entry requirement") {
                        if isSameCountry {
                            Label("This is your home country — no entry requirements apply.", systemImage: "house.fill")
                                .foregroundColor(.secondary)
                        } else if let result {
                            ResultCard(
                                entry: result,
                                enrichment: destination.flatMap { store.enrichment(for: $0.code) },
                                purpose: purpose
                            )
                        } else {
                            Label("No data available for this passport/destination pair.", systemImage: "questionmark.circle")
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Entry Check")
            .sheet(isPresented: $showingPassportPicker) {
                CountryPickerView(title: "Your passport", countries: store.countries, selection: $passport)
            }
            .sheet(isPresented: $showingDestinationPicker) {
                CountryPickerView(title: "Destination", countries: store.countries, selection: $destination)
            }
        }
    }

    @ViewBuilder
    private func countryRow(selected: Country?, placeholder: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                if let selected {
                    Text(selected.flag)
                    Text(selected.name)
                        .foregroundColor(.primary)
                } else {
                    Text(placeholder)
                        .foregroundColor(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
        }
    }
}

struct ResultCard: View {
    let entry: RequirementEntry
    var enrichment: DestinationEnrichment?
    var purpose: TravelPurpose = .tourism

    private var category: RequirementCategory { RequirementCategory(raw: entry.status) }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: category.systemImage)
                    .foregroundColor(category.color)
                Text(category.label)
                    .font(.headline)
            }
            .opacity(purpose.overridesBaseRule ? 0.5 : 1)

            if let caveat = purpose.caveat {
                Label(caveat, systemImage: "exclamationmark.bubble.fill")
                    .font(.subheadline)
                    .foregroundColor(purpose.overridesBaseRule ? .red : .orange)
            }

            if let days = entry.days {
                Text("Stay allowed: up to \(days) day\(days == 1 ? "" : "s")")
                    .font(.subheadline)
            }

            Text(category.summary)
                .font(.subheadline)
                .foregroundColor(.secondary)

            if let enrichment {
                if enrichment.feeApplies(to: entry.status), let fee = enrichment.fee {
                    Label("Cost: \(fee)", systemImage: "creditcard")
                        .font(.subheadline)
                }

                if let notes = enrichment.notes {
                    Text(notes)
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }

                if let link = enrichment.link, let url = URL(string: link) {
                    Link(destination: url) {
                        Label(enrichment.linkLabel ?? "Official application site", systemImage: "arrow.up.right.square")
                            .font(.subheadline)
                    }
                }
            }

            Divider()

            Text(disclaimer)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 6)
    }

    private var disclaimer: String {
        var text = "Based on community-sourced data, last updated \(DataStore.dataAsOf)."
        if let checked = enrichment?.lastChecked {
            text += " Fee and application details last checked \(checked)."
        }
        text += " Always confirm with an official embassy or government source before you travel — requirements can change without notice."
        return text
    }
}

#Preview {
    ContentView()
        .environmentObject(DataStore())
}
