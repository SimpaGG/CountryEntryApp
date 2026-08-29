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
