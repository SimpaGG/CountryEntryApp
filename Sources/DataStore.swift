import Foundation
import Combine

/// Loads the bundled Tier 1 dataset (countries + bilateral visa requirement table)
/// and provides fast in-memory lookups. No network calls — everything ships in the app bundle.
final class DataStore: ObservableObject {
    @Published var countries: [Country] = []
    @Published var loadError: String?

    private var requirements: [String: [String: RequirementEntry]] = [:]

    /// The upstream dataset's own "last updated" date.
    /// Source: github.com/imorte/passport-index-data (MIT licensed), a successor to
    /// the widely-used ilyankou/passport-index-dataset project.
    static let dataAsOf: String = "17 February 2026"

    init() {
        loadCountries()
        loadRequirements()
    }

    private func loadCountries() {
        guard let url = Bundle.main.url(forResource: "countries", withExtension: "json") else {
            loadError = "countries.json not found in app bundle."
            return
        }
        do {
            let data = try Data(contentsOf: url)
            countries = try JSONDecoder().decode([Country].self, from: data)
        } catch {
            loadError = "Failed to load countries.json: \(error.localizedDescription)"
        }
    }

    private func loadRequirements() {
        guard let url = Bundle.main.url(forResource: "requirements", withExtension: "json") else {
            loadError = "requirements.json not found in app bundle."
            return
        }
        do {
            let data = try Data(contentsOf: url)
            requirements = try JSONDecoder().decode([String: [String: RequirementEntry]].self, from: data)
        } catch {
            loadError = "Failed to load requirements.json: \(error.localizedDescription)"
        }
    }

    /// Returns nil if the passport and destination are the same country, or if no
    /// data exists for this specific pair.
    func lookup(passport: String, destination: String) -> RequirementEntry? {
        guard passport != destination else { return nil }
        return requirements[passport]?[destination]
    }
}
