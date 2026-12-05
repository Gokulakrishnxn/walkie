import Foundation

struct Profile: Codable, Identifiable, Hashable, Sendable {
    let id: UUID
    var name: String
    var phone: String
    var color: String
}

struct NewProfile: Encodable, Sendable {
    let id: UUID
    let name: String
    let phone: String
    let color: String
}

struct VoiceMessage: Codable, Identifiable, Hashable, Sendable {
    let id: UUID
    let senderId: UUID
    let recipientId: UUID
    let audioPath: String
    let duration: Double
    let createdAt: String
    var playedAt: String?

    enum CodingKeys: String, CodingKey {
        case id
        case senderId = "sender_id"
        case recipientId = "recipient_id"
        case audioPath = "audio_path"
        case duration
        case createdAt = "created_at"
        case playedAt = "played_at"
    }

    var date: Date { PostgresDate.parse(createdAt) ?? .now }

    /// The other person in the conversation, from `me`'s point of view.
    func peer(of me: UUID) -> UUID { senderId == me ? recipientId : senderId }
}

struct NewVoiceMessage: Encodable, Sendable {
    let senderId: UUID
    let recipientId: UUID
    let audioPath: String
    let duration: Double

    enum CodingKeys: String, CodingKey {
        case senderId = "sender_id"
        case recipientId = "recipient_id"
        case audioPath = "audio_path"
        case duration
    }
}

enum PostgresDate {
    private static let withFraction: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()
    private static let plain = ISO8601DateFormatter()

    static func parse(_ s: String) -> Date? {
        if let d = withFraction.date(from: s) ?? plain.date(from: s) { return d }
        // Postgres can send 6 fractional digits; trim to 3 and retry.
        guard let dot = s.firstIndex(of: "."),
              let tz = s[dot...].firstIndex(where: { $0 == "+" || $0 == "-" || $0 == "Z" }) else { return nil }
        let fraction = s[s.index(after: dot)..<tz].prefix(3)
        return withFraction.date(from: s[..<dot] + "." + fraction + s[tz...])
    }

    static func now() -> String { withFraction.string(from: .now) }
}

extension Date {
    var walkieShort: String {
        let seconds = Date.now.timeIntervalSince(self)
        if seconds < 60 { return "now" }
        if Calendar.current.isDateInToday(self) { return formatted(date: .omitted, time: .shortened) }
        return formatted(.dateTime.day().month(.abbreviated))
    }
}

extension TimeInterval {
    var clipLength: String {
        let s = Int(rounded())
        return s < 60 ? "0:\(String(format: "%02d", s))" : "\(s / 60):\(String(format: "%02d", s % 60))"
    }
}
