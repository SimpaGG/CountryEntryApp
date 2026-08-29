import Foundation
import SwiftUI

struct Country: Identifiable, Codable, Hashable {
    let code: String
    let name: String

    var id: String { code }

    /// Converts an ISO-2 code into its flag emoji (e.g. "ZA" -> 🇿🇦)
    var flag: String {
        let base: UInt32 = 127397
        var scalarView = String.UnicodeScalarView()
        for scalar in code.uppercased().unicodeScalars {
            if let flagScalar = Unicode.Scalar(base + scalar.value) {
                scalarView.append(flagScalar)
            }
        }
        return String(scalarView)
    }
}

struct RequirementEntry: Codable {
    let status: String
    let days: Int?
}

/// Curated per-destination details layered on top of the bilateral table:
/// fees, official application links, and practical notes. Hand-maintained in
/// enrichments.json — no free dataset provides this information.
struct DestinationEnrichment: Codable {
    let fee: String?
    /// Base statuses the fee applies to (e.g. only when the result is
    /// "visa on arrival"), so exempt passports don't see an irrelevant fee.
    let feeFor: [String]?
    let link: String?
    let linkLabel: String?
    let notes: String?
    let lastChecked: String?

    func feeApplies(to status: String) -> Bool {
        guard fee != nil else { return false }
        guard let feeFor else { return true }
        return feeFor.contains(status.lowercased())
    }
}

/// Why the user is travelling. The bilateral table reflects short visits
/// (tourism); other purposes get honest general guidance until per-country
/// purpose rules are curated.
enum TravelPurpose: String, CaseIterable, Identifiable {
    case tourism = "Tourism"
    case business = "Business"
    case work = "Work"
    case study = "Study"
    case transit = "Transit"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .tourism: return "beach.umbrella"
        case .business: return "briefcase"
        case .work: return "hammer"
        case .study: return "graduationcap"
        case .transit: return "airplane"
        }
    }

    /// Caveat shown with the result when the base rule may not cover this purpose.
    var caveat: String? {
        switch self {
        case .tourism:
            return nil
        case .business:
            return "Short business visits (meetings, conferences, negotiations) usually follow the same rules as tourism — but any paid or hands-on work does not."
        case .work:
            return "Tourist entry rules do not apply to employment. Nearly every country requires a dedicated work visa or permit arranged before travel, regardless of what is shown above."
        case .study:
            return "Short courses may be fine on tourist entry, but longer study almost always requires a student visa — even where tourist entry is visa-free."
        case .transit:
            return "If you stay airside many countries don't require entry at all, while some require a transit visa even without leaving the airport. Check both the airport's and your airline's rules."
        }
    }

    /// Whether the base result should be visually de-emphasised because it
    /// likely doesn't answer the user's real question.
    var overridesBaseRule: Bool {
        self == .work || self == .study
    }
}

enum RequirementCategory {
    case visaFree
    case visaOnArrival
    case eta
    case eVisa
    case visaRequired
    case noAdmission
    case unknown

    init(raw: String) {
        switch raw.lowercased() {
        case "visa free": self = .visaFree
        case "visa on arrival": self = .visaOnArrival
        case "eta": self = .eta
        case "e-visa": self = .eVisa
        case "visa required": self = .visaRequired
        case "no admission": self = .noAdmission
        default: self = .unknown
        }
    }

    var label: String {
        switch self {
        case .visaFree: return "Visa Free"
        case .visaOnArrival: return "Visa on Arrival"
        case .eta: return "Electronic Travel Authorization (eTA)"
        case .eVisa: return "e-Visa Required"
        case .visaRequired: return "Visa Required"
        case .noAdmission: return "No Admission"
        case .unknown: return "Unknown"
        }
    }

    var summary: String {
        switch self {
        case .visaFree: return "You can enter without applying for a visa in advance."
        case .visaOnArrival: return "A visa is issued when you land — no advance application needed."
        case .eta: return "You must apply for an electronic travel authorization before you fly."
        case .eVisa: return "You must apply for an e-visa online before you travel."
        case .visaRequired: return "You must obtain a visa from an embassy or consulate before you travel."
        case .noAdmission: return "Entry is not currently permitted for this passport."
        case .unknown: return "No data available for this combination."
        }
    }

    var color: Color {
        switch self {
        case .visaFree, .visaOnArrival: return .green
        case .eta, .eVisa: return .orange
        case .visaRequired: return .red
        case .noAdmission: return .black
        case .unknown: return .gray
        }
    }

    /// Hero-card gradient. Kept slightly darker than the plain `color`
    /// so white text stays readable in both light and dark mode.
    var gradient: LinearGradient {
        let colors: [Color]
        switch self {
        case .visaFree:
            colors = [Color(red: 0.09, green: 0.64, blue: 0.29), Color(red: 0.02, green: 0.44, blue: 0.25)]
        case .visaOnArrival:
            colors = [Color(red: 0.13, green: 0.59, blue: 0.53), Color(red: 0.04, green: 0.41, blue: 0.42)]
        case .eta, .eVisa:
            colors = [Color(red: 0.93, green: 0.55, blue: 0.13), Color(red: 0.78, green: 0.36, blue: 0.06)]
        case .visaRequired:
            colors = [Color(red: 0.85, green: 0.24, blue: 0.22), Color(red: 0.62, green: 0.11, blue: 0.16)]
        case .noAdmission:
            colors = [Color(red: 0.25, green: 0.25, blue: 0.28), Color(red: 0.09, green: 0.09, blue: 0.11)]
        case .unknown:
            colors = [Color(red: 0.52, green: 0.53, blue: 0.56), Color(red: 0.36, green: 0.37, blue: 0.40)]
        }
        return LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    /// Short badge text used on the hero card.
    var shortLabel: String {
        switch self {
        case .visaFree: return "Visa Free"
        case .visaOnArrival: return "Visa on Arrival"
        case .eta: return "eTA Required"
        case .eVisa: return "e-Visa Required"
        case .visaRequired: return "Visa Required"
        case .noAdmission: return "No Admission"
        case .unknown: return "Unknown"
        }
    }

    var systemImage: String {
        switch self {
        case .visaFree, .visaOnArrival: return "checkmark.circle.fill"
        case .eta, .eVisa: return "doc.text.fill"
        case .visaRequired: return "exclamationmark.triangle.fill"
        case .noAdmission: return "xmark.octagon.fill"
        case .unknown: return "questionmark.circle.fill"
        }
    }
}
