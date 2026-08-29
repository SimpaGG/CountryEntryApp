import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: DataStore
    @State private var passport: Country?
    @State private var destination: Country?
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

                if passport != nil && destination != nil {
                    Section("Entry requirement") {
                        if isSameCountry {
                            Label("This is your home country — no entry requirements apply.", systemImage: "house.fill")
                                .foregroundColor(.secondary)
                        } else if let result {
                            ResultCard(entry: result)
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
    private var category: RequirementCategory { RequirementCategory(raw: entry.status) }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: category.systemImage)
                    .foregroundColor(category.color)
                Text(category.label)
                    .font(.headline)
            }

            if let days = entry.days {
                Text("Stay allowed: up to \(days) day\(days == 1 ? "" : "s")")
                    .font(.subheadline)
            }

            Text(category.summary)
                .font(.subheadline)
                .foregroundColor(.secondary)

            Divider()

            Text("Based on community-sourced data, last updated \(DataStore.dataAsOf). Always confirm with an official embassy or government source before you travel — requirements can change without notice.")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 6)
    }
}

#Preview {
    ContentView()
        .environmentObject(DataStore())
}
