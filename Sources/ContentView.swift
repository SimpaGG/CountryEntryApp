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

    private var enrichment: DestinationEnrichment? {
        destination.flatMap { store.enrichment(for: $0.code) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    if let error = store.loadError {
                        Text(error)
                            .font(.footnote)
                            .foregroundColor(.red)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                            .background(cardShape.fill(Color.red.opacity(0.1)))
                    }

                    tripCard

                    purposeChips

                    if passport != nil && destination != nil {
                        if isSameCountry {
                            homeCountryCard
                        } else if let result {
                            ResultHeroCard(entry: result, passport: passport, destination: destination, purpose: purpose)
                            if let caveat = purpose.caveat {
                                CaveatCard(text: caveat, isStrong: purpose.overridesBaseRule)
                            }
                            DetailsCard(entry: result, enrichment: enrichment)
                            disclaimerText
                        } else {
                            noDataCard
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 24)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Entry Check")
            .sheet(isPresented: $showingPassportPicker) {
                CountryPickerView(title: "Your passport", countries: store.countries, selection: $passport)
            }
            .sheet(isPresented: $showingDestinationPicker) {
                CountryPickerView(title: "Destination", countries: store.countries, selection: $destination)
            }
        }
    }

    // MARK: - Trip card

    private var tripCard: some View {
        VStack(spacing: 0) {
            countryRow(
                icon: "person.text.rectangle",
                caption: "Passport",
                selected: passport,
                placeholder: "Select your passport"
            ) { showingPassportPicker = true }

            HStack {
                Rectangle()
                    .fill(Color(.separator).opacity(0.5))
                    .frame(height: 0.5)
                Button {
                    swap(&passport, &destination)
                } label: {
                    Image(systemName: "arrow.up.arrow.down")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.accentColor)
                        .padding(7)
                        .background(Circle().fill(Color.accentColor.opacity(0.12)))
                }
                .accessibilityLabel("Swap passport and destination")
                Rectangle()
                    .fill(Color(.separator).opacity(0.5))
                    .frame(height: 0.5)
            }
            .padding(.horizontal)

            countryRow(
                icon: "airplane.arrival",
                caption: "Destination",
                selected: destination,
                placeholder: "Select destination"
            ) { showingDestinationPicker = true }
        }
        .background(cardShape.fill(Color(.secondarySystemGroupedBackground)))
    }

    private func countryRow(icon: String, caption: String, selected: Country?, placeholder: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(Color.accentColor.opacity(0.12))
                        .frame(width: 44, height: 44)
                    if let selected {
                        Text(selected.flag).font(.title2)
                    } else {
                        Image(systemName: icon)
                            .foregroundColor(.accentColor)
                    }
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(caption)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(selected?.name ?? placeholder)
                        .font(.body.weight(selected == nil ? .regular : .semibold))
                        .foregroundColor(selected == nil ? .secondary : .primary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundColor(Color(.tertiaryLabel))
            }
            .padding()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Purpose chips

    private var purposeChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(TravelPurpose.allCases) { p in
                    Button {
                        withAnimation(.snappy) { purpose = p }
                    } label: {
                        Label(p.rawValue, systemImage: p.systemImage)
                            .font(.subheadline.weight(.medium))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .background(
                                Capsule().fill(purpose == p ? Color.accentColor : Color(.secondarySystemGroupedBackground))
                            )
                            .foregroundColor(purpose == p ? .white : .primary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 2)
            .padding(.vertical, 2)
        }
    }

    // MARK: - Simple state cards

    private var homeCountryCard: some View {
        HStack(spacing: 12) {
            Image(systemName: "house.fill")
                .foregroundColor(.accentColor)
            Text("This is your home country — no entry requirements apply.")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(cardShape.fill(Color(.secondarySystemGroupedBackground)))
    }

    private var noDataCard: some View {
        HStack(spacing: 12) {
            Image(systemName: "questionmark.circle")
                .foregroundColor(.secondary)
            Text("No data available for this passport/destination pair.")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(cardShape.fill(Color(.secondarySystemGroupedBackground)))
    }

    private var disclaimerText: some View {
        var text = "Based on community-sourced data, last updated \(DataStore.dataAsOf)."
        if let checked = enrichment?.lastChecked {
            text += " Fee and application details last checked \(checked)."
        }
        text += " Always confirm with an official embassy or government source before you travel."
        return Text(text)
            .font(.caption2)
            .foregroundColor(Color(.tertiaryLabel))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 4)
    }
}

private let cardShape = RoundedRectangle(cornerRadius: 20, style: .continuous)

// MARK: - Hero result card

struct ResultHeroCard: View {
    let entry: RequirementEntry
    let passport: Country?
    let destination: Country?
    var purpose: TravelPurpose = .tourism

    private var category: RequirementCategory { RequirementCategory(raw: entry.status) }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                if let passport, let destination {
                    HStack(spacing: 8) {
                        Text(passport.flag)
                        Image(systemName: "arrow.right")
                            .font(.caption.weight(.bold))
                            .foregroundColor(.white.opacity(0.7))
                        Text(destination.flag)
                        Text(destination.name)
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(.white.opacity(0.9))
                            .lineLimit(1)
                    }
                }
                Spacer()
                if let days = entry.days {
                    Text("\(days) days")
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Capsule().fill(Color.white.opacity(0.22)))
                        .foregroundColor(.white)
                }
            }

            HStack(spacing: 12) {
                Image(systemName: category.systemImage)
                    .font(.system(size: 34, weight: .semibold))
                Text(category.shortLabel)
                    .font(.title.weight(.bold))
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
            }
            .foregroundColor(.white)

            Text(category.summary)
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.85))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardShape.fill(category.gradient))
        .opacity(purpose.overridesBaseRule ? 0.55 : 1)
        .shadow(color: category.color.opacity(0.3), radius: 12, y: 6)
    }
}

// MARK: - Caveat card

struct CaveatCard: View {
    let text: String
    let isStrong: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: isStrong ? "exclamationmark.triangle.fill" : "info.circle.fill")
                .foregroundColor(isStrong ? .red : .orange)
                .padding(.top, 1)
            Text(text)
                .font(.subheadline)
                .foregroundColor(.primary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(cardShape.fill((isStrong ? Color.red : Color.orange).opacity(0.12)))
    }
}

// MARK: - Details card

struct DetailsCard: View {
    let entry: RequirementEntry
    let enrichment: DestinationEnrichment?

    private var hasContent: Bool {
        guard let enrichment else { return false }
        return enrichment.feeApplies(to: entry.status) || enrichment.notes != nil || enrichment.link != nil
    }

    var body: some View {
        if let enrichment, hasContent {
            VStack(alignment: .leading, spacing: 14) {
                Text("Good to know")
                    .font(.headline)

                if enrichment.feeApplies(to: entry.status), let fee = enrichment.fee {
                    HStack(spacing: 12) {
                        detailIcon("creditcard.fill", tint: .blue)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Cost")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(fee)
                                .font(.subheadline.weight(.semibold))
                        }
                    }
                }

                if let notes = enrichment.notes {
                    HStack(alignment: .top, spacing: 12) {
                        detailIcon("lightbulb.fill", tint: .yellow)
                        Text(notes)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                if let link = enrichment.link, let url = URL(string: link) {
                    Link(destination: url) {
                        HStack(spacing: 12) {
                            detailIcon("safari.fill", tint: .accentColor)
                            Text(enrichment.linkLabel ?? "Official application site")
                                .font(.subheadline.weight(.semibold))
                                .foregroundColor(.accentColor)
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(.accentColor)
                        }
                    }
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(cardShape.fill(Color(.secondarySystemGroupedBackground)))
        }
    }

    private func detailIcon(_ name: String, tint: Color) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(tint.opacity(0.15))
                .frame(width: 32, height: 32)
            Image(systemName: name)
                .font(.subheadline)
                .foregroundColor(tint)
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(DataStore())
}
