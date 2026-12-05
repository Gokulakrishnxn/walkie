import Foundation
import Observation
import Supabase

/// Voice clips: sending, the conversation history, and live incoming clips over Supabase Realtime.
@MainActor @Observable
final class VoiceStore {
    let audio = AudioEngine()

    /// Newest first.
    private(set) var recent: [VoiceMessage] = []
    private(set) var threads: [UUID: [VoiceMessage]] = [:]
    private(set) var isSending = false
    private(set) var isLive = false

    /// Friend whose Talk screen is open; their clips play hands-free like a real walkie-talkie.
    var focusedFriend: UUID?
    var autoPlay: Bool {
        get { UserDefaults.standard.object(forKey: "autoPlay") as? Bool ?? true }
        set { UserDefaults.standard.set(newValue, forKey: "autoPlay") }
    }

    private var me: UUID?
    private var channel: RealtimeChannelV2?
    private var listenTask: Task<Void, Never>?
    private var playQueue: [VoiceMessage] = []

    private var client: SupabaseClient { Backend.client }

    // MARK: Lifecycle

    func start(me: UUID) async {
        guard self.me != me else { return }
        await stop()
        self.me = me
        await loadRecent()
        await subscribe(me: me)
    }

    func stop() async {
        listenTask?.cancel()
        listenTask = nil
        if let channel { await client.removeChannel(channel) }
        channel = nil
        isLive = false
        me = nil
        recent = []
        threads = [:]
        playQueue = []
        audio.stopPlayback()
    }

    private func subscribe(me: UUID) async {
        let channel = client.channel("inbox-\(me.uuidString.lowercased())")
        let inserts = channel.postgresChange(
            InsertAction.self, schema: "public", table: "messages",
            filter: .eq("recipient_id", value: me.uuidString.lowercased())
        )
        self.channel = channel
        listenTask = Task { [weak self] in
            for await insert in inserts {
                guard let message = try? insert.decodeRecord(as: VoiceMessage.self, decoder: JSONDecoder()) else { continue }
                await self?.received(message)
            }
        }
        do {
            try await channel.subscribeWithError()
            isLive = true
        } catch {
            isLive = false
        }
    }

    // MARK: Loading

    func loadRecent() async {
        guard let me else { return }
        let id = me.uuidString.lowercased()
        do {
            recent = try await client.from("messages").select()
                .or("sender_id.eq.\(id),recipient_id.eq.\(id)")
                .order("created_at", ascending: false)
                .limit(60).execute().value
        } catch {}
    }

    func loadThread(with friend: UUID) async {
        guard let me else { return }
        let a = me.uuidString.lowercased(), b = friend.uuidString.lowercased()
        do {
            let rows: [VoiceMessage] = try await client.from("messages").select()
                .or("and(sender_id.eq.\(a),recipient_id.eq.\(b)),and(sender_id.eq.\(b),recipient_id.eq.\(a))")
                .order("created_at", ascending: false)
                .limit(50).execute().value
            threads[friend] = rows
        } catch {}
    }

    func thread(with friend: UUID) -> [VoiceMessage] {
        guard let me else { return threads[friend] ?? [] }
        return threads[friend] ?? recent.filter { $0.peer(of: me) == friend }
    }

    func unplayedCount(from friend: UUID) -> Int {
        recent.filter { $0.senderId == friend && $0.playedAt == nil }.count
    }

    func lastMessage(with friend: UUID) -> VoiceMessage? {
        guard let me else { return nil }
        return recent.first { $0.peer(of: me) == friend }
    }

    // MARK: Sending

    func send(clip: URL, duration: TimeInterval, to friend: UUID) async throws {
        guard let me else { return }
        isSending = true
        defer { isSending = false }
        let data = try Data(contentsOf: clip)
        let path = "\(me.uuidString.lowercased())/\(UUID().uuidString.lowercased()).m4a"
        try await client.storage.from(Backend.voiceBucket)
            .upload(path, data: data, options: FileOptions(contentType: "audio/mp4"))
        let message: VoiceMessage = try await client.from("messages")
            .insert(NewVoiceMessage(senderId: me, recipientId: friend, audioPath: path, duration: duration))
            .select().single().execute().value
        try? FileManager.default.removeItem(at: clip)
        insert(message)
    }

    // MARK: Receiving & playback

    private func received(_ message: VoiceMessage) {
        insert(message)
        guard autoPlay || message.senderId == focusedFriend else { return }
        playQueue.append(message)
        if audio.playingId == nil && !audio.isRecording { playNext() }
    }

    private func playNext() {
        guard !playQueue.isEmpty else { return }
        let next = playQueue.removeFirst()
        Task { await play(next) }
    }

    func play(_ message: VoiceMessage) async {
        if audio.playingId == message.id { audio.stopPlayback(); return }
        do {
            let data = try await client.storage.from(Backend.voiceBucket).download(path: message.audioPath)
            try audio.play(data, id: message.id) { [weak self] in self?.playNext() }
            await markPlayed(message)
        } catch {
            playNext()
        }
    }

    private func markPlayed(_ message: VoiceMessage) async {
        guard message.recipientId == me, message.playedAt == nil else { return }
        let now = PostgresDate.now()
        var updated = message
        updated.playedAt = now
        insert(updated)
        _ = try? await client.from("messages").update(["played_at": now])
            .eq("id", value: message.id).execute()
    }

    private func insert(_ message: VoiceMessage) {
        guard let me else { return }
        func merge(_ list: inout [VoiceMessage]) {
            list.removeAll { $0.id == message.id }
            list.append(message)
            list.sort { $0.date > $1.date }
        }
        merge(&recent)
        let peer = message.peer(of: me)
        if threads[peer] != nil { merge(&threads[peer, default: []]) }
    }
}
