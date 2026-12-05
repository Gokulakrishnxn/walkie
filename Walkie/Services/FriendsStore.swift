import Foundation
import Observation
import Supabase

/// Friends list, plus adding people by phone number or invite code.
@MainActor @Observable
final class FriendsStore {
    private(set) var friends: [Profile] = []
    private(set) var inviteCode: String?
    private(set) var isLoading = false

    private var client: SupabaseClient { Backend.client }

    func friend(_ id: UUID) -> Profile? { friends.first { $0.id == id } }

    func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            friends = try await client.rpc("my_friends").execute().value
        } catch {
            // Keep the last list on screen when offline.
        }
    }

    @discardableResult
    func add(phone: String) async throws -> Profile {
        let profile: Profile = try await client
            .rpc("add_friend_by_phone", params: ["p_phone": phone]).execute().value
        insert(profile)
        return profile
    }

    @discardableResult
    func accept(code: String) async throws -> Profile {
        let profile: Profile = try await client
            .rpc("accept_invite", params: ["p_code": code]).execute().value
        insert(profile)
        return profile
    }

    func remove(_ friend: Profile) async throws {
        try await client.rpc("remove_friend", params: ["p_friend": friend.id.uuidString.lowercased()]).execute()
        friends.removeAll { $0.id == friend.id }
    }

    /// Fetches (or creates) my personal invite code.
    func ensureInviteCode() async {
        guard inviteCode == nil else { return }
        inviteCode = try? await client.rpc("create_invite").execute().value
    }

    func inviteLink(_ code: String) -> URL {
        URL(string: "\(Backend.inviteScheme)://invite/\(code)")!
    }

    func inviteMessage(code: String, me: Profile) -> String {
        """
        Hey! Talk to me on Walkie 📻 push-to-talk for family & friends.
        Open: \(inviteLink(code).absoluteString)
        Or add me by number \(me.phone), or with invite code \(code).
        """
    }

    func reset() {
        friends = []
        inviteCode = nil
    }

    private func insert(_ profile: Profile) {
        friends.removeAll { $0.id == profile.id }
        friends.append(profile)
        friends.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }
}
