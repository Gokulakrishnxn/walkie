import Foundation
import Observation
import Supabase

/// Who is signed in, and which part of the app to show.
@MainActor @Observable
final class AppSession {
    enum Phase: Equatable { case loading, signedOut, needsProfile, ready }

    private(set) var phase: Phase = .loading
    private(set) var me: Profile?
    private(set) var userId: UUID?

    /// Name typed during sign-up, used to create the profile once the OTP is verified.
    var pendingName: String?
    /// Invite code from a `walkie://invite/CODE` link, accepted once signed in.
    var pendingInvite: String?

    private var client: SupabaseClient { Backend.client }

    func start() async {
        guard Backend.isConfigured else { phase = .signedOut; return }
        for await (event, session) in client.auth.authStateChanges {
            switch event {
            case .initialSession, .signedIn, .signedOut, .userDeleted:
                await apply(session)
            default:
                break
            }
        }
    }

    /// Set when the profile couldn't be loaded (usually offline); the loading screen offers a retry.
    private(set) var loadError: String?

    private func apply(_ session: Session?) async {
        guard let session else {
            me = nil; userId = nil; phase = .signedOut
            return
        }
        userId = session.user.id
        await loadProfile()
    }

    func loadProfile() async {
        guard let userId else { return }
        loadError = nil
        do {
            let rows: [Profile] = try await client.from("profiles")
                .select().eq("id", value: userId).execute().value
            if let profile = rows.first {
                me = profile; phase = .ready
            } else if let name = pendingName {
                try await createProfile(name: name)
            } else {
                phase = .needsProfile
            }
        } catch {
            loadError = error.friendly
            phase = .loading
        }
    }

    // MARK: Auth

    func sendCode(to phone: String, isSignUp: Bool) async throws {
        try await client.auth.signInWithOTP(phone: phone, shouldCreateUser: isSignUp)
    }

    func verify(phone: String, code: String) async throws {
        try await client.auth.verifyOTP(phone: phone, token: code, type: .sms)
        // authStateChanges emits .signedIn, which loads (or creates) the profile.
    }

    func createProfile(name: String) async throws {
        guard let userId else { return }
        let color = W.avatarPalette.randomElement()?.key ?? "signal"
        let phone = client.auth.currentUser?.phone ?? ""
        let profile: Profile = try await client.from("profiles")
            .upsert(NewProfile(id: userId, name: name.trimmingCharacters(in: .whitespaces), phone: phone, color: color))
            .select().single().execute().value
        me = profile
        pendingName = nil
        phase = .ready
    }

    func update(name: String? = nil, color: String? = nil) async throws {
        guard var profile = me else { return }
        if let name { profile.name = name.trimmingCharacters(in: .whitespaces) }
        if let color { profile.color = color }
        struct Patch: Encodable { let name: String; let color: String }
        try await client.from("profiles")
            .update(Patch(name: profile.name, color: profile.color))
            .eq("id", value: profile.id).execute()
        me = profile
    }

    func signOut() async {
        try? await client.auth.signOut()
        me = nil; userId = nil; phase = .signedOut
    }

    // MARK: Deep links

    /// Accepts `walkie://invite/CODE` and `walkie://invite?code=CODE`.
    func handle(_ url: URL) {
        guard url.scheme == Backend.inviteScheme, url.host == "invite" else { return }
        let fromPath = url.pathComponents.dropFirst().first
        let fromQuery = URLComponents(url: url, resolvingAgainstBaseURL: false)?
            .queryItems?.first { $0.name == "code" }?.value
        if let code = fromPath ?? fromQuery, !code.isEmpty { pendingInvite = code.uppercased() }
    }
}
