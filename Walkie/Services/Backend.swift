import Foundation
import Supabase

/// The single Supabase client. Host and anon key come from `Secrets.xcconfig` via Info.plist.
enum Backend {
    static let host = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_HOST") as? String ?? ""
    static let anonKey = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_ANON_KEY") as? String ?? ""

    static var isConfigured: Bool { !host.isEmpty && !anonKey.isEmpty && !host.contains("$(") }

    static let client = SupabaseClient(
        supabaseURL: URL(string: "https://\(isConfigured ? host : "not-configured.supabase.co")")!,
        supabaseKey: isConfigured ? anonKey : "missing-key"
    )

    static let voiceBucket = "voice"
    static let inviteScheme = "walkie"
}

extension Error {
    /// A short, human message for an alert or inline error.
    var friendly: String {
        if let e = self as? PostgrestError { return e.message }
        if let e = self as? AuthError {
            let msg = e.message
            if msg.localizedCaseInsensitiveContains("signups not allowed") || msg.localizedCaseInsensitiveContains("user not found") {
                return "No Walkie account uses this number. Tap Get started to sign up."
            }
            if msg.localizedCaseInsensitiveContains("expired") || msg.localizedCaseInsensitiveContains("invalid") {
                return "That code didn't work. Check it or send a new one."
            }
            return msg
        }
        if (self as? URLError) != nil { return "You're offline. Check your connection." }
        return localizedDescription
    }
}
