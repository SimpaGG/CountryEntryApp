import SwiftUI

struct CountryPickerView: View {
    let title: String
    let countries: [Country]
    @Binding var selection: Country?
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""

    private var filtered: [Country] {
        guard !query.isEmpty else { return countries }
        return countries.filter {
            $0.name.localizedCaseInsensitiveContains(query) ||
            $0.code.localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        NavigationStack {
            List(filtered) { country in
                Button {
                    selection = country
                    dismiss()
                } label: {
                    HStack(spacing: 14) {
                        Text(country.flag)
                            .font(.title2)
                        Text(country.name)
                            .foregroundColor(.primary)
                        Spacer()
                        if selection?.code == country.code {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.accentColor)
                        } else {
                            Text(country.code)
                                .font(.caption.weight(.medium))
                                .foregroundColor(Color(.tertiaryLabel))
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
            .listStyle(.plain)
            .searchable(text: $query, prompt: "Search countries")
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
