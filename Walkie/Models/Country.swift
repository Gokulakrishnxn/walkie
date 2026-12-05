import Foundation

struct Country: Identifiable, Hashable, Sendable {
    let id: String      // ISO 3166 code, e.g. "IN"
    let dial: String    // e.g. "+91"

    var name: String { Locale.current.localizedString(forRegionCode: id) ?? id }

    var flag: String {
        id.unicodeScalars
            .compactMap { UnicodeScalar(127397 + $0.value) }
            .map(String.init).joined()
    }

    static let all: [Country] = [
        ("AE", "+971"), ("AR", "+54"), ("AT", "+43"), ("AU", "+61"), ("BD", "+880"),
        ("BE", "+32"), ("BR", "+55"), ("CA", "+1"), ("CH", "+41"), ("CL", "+56"),
        ("CN", "+86"), ("CO", "+57"), ("CZ", "+420"), ("DE", "+49"), ("DK", "+45"),
        ("EG", "+20"), ("ES", "+34"), ("FI", "+358"), ("FR", "+33"), ("GB", "+44"),
        ("GR", "+30"), ("HK", "+852"), ("ID", "+62"), ("IE", "+353"), ("IL", "+972"),
        ("IN", "+91"), ("IT", "+39"), ("JP", "+81"), ("KE", "+254"), ("KR", "+82"),
        ("LK", "+94"), ("MX", "+52"), ("MY", "+60"), ("NG", "+234"), ("NL", "+31"),
        ("NO", "+47"), ("NP", "+977"), ("NZ", "+64"), ("PH", "+63"), ("PK", "+92"),
        ("PL", "+48"), ("PT", "+351"), ("QA", "+974"), ("RU", "+7"), ("SA", "+966"),
        ("SE", "+46"), ("SG", "+65"), ("TH", "+66"), ("TR", "+90"), ("UA", "+380"),
        ("US", "+1"), ("VN", "+84"), ("ZA", "+27"),
    ]
    .map { Country(id: $0.0, dial: $0.1) }
    .sorted { $0.name < $1.name }

    static var current: Country {
        let region = Locale.current.region?.identifier ?? "US"
        return all.first { $0.id == region } ?? all.first { $0.id == "US" }!
    }

    /// Joins the dial code and a locally typed number into E.164 (`+919876543210`).
    func e164(_ local: String) -> String {
        var digits = local.filter(\.isNumber)
        while digits.hasPrefix("0") { digits.removeFirst() }
        return dial + digits
    }
}
