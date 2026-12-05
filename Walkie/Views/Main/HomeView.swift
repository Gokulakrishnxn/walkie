import SwiftUI

struct HomeView: View {
    var openFriends: () -> Void

    @Environment(AppSession.self) private var session
    @Environment(FriendsStore.self) private var friends
    @Environment(VoiceStore.self) private var voice

    private let columns = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    header
                    if friends.friends.isEmpty && !friends.isLoading {
                        emptyState
                    } else {
                        channels
                        if !voice.recent.isEmpty { recentList }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
            .background(W.bg.ignoresSafeArea())
            .refreshable {
                await friends.load()
                await voice.loadRecent()
            }
            .navigationDestination(for: Profile.self) { TalkView(friend: $0) }
        }
    }

    // MARK: Sections

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Hey, \(session.me?.name.split(separator: " ").first.map(String.init) ?? "there")")
                    .font(W.title(32)).foregroundStyle(W.ink)
                Pill(text: voice.isLive ? "On air" : "Connecting…", color: voice.isLive ? W.live : W.muted)
            }
            Spacer()
            if let me = session.me {
                AvatarView(name: me.name, color: me.color, size: 52, isLive: voice.isLive)
            }
        }
        .padding(.top, 12)
    }

    private var channels: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionTitle("Channels", action: ("Add", openFriends))
            LazyVGrid(columns: columns, spacing: 14) {
                ForEach(friends.friends) { friend in
                    NavigationLink(value: friend) { ChannelTile(friend: friend) }
                        .buttonStyle(.plain)
                }
            }
        }
    }

    private var recentList: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("Recent")
            VStack(spacing: 0) {
                ForEach(voice.recent.prefix(12)) { message in
                    RecentRow(message: message)
                    if message.id != voice.recent.prefix(12).last?.id {
                        Divider().overlay(W.line).padding(.leading, 70)
                    }
                }
            }
            .background(W.card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "person.2.wave.2.fill")
                .font(.system(size: 44)).foregroundStyle(W.signal)
            Text("Your channels are quiet").font(W.title(22)).foregroundStyle(W.ink)
            Text("Invite family and friends with a link or add them by phone number. Each friend becomes a channel you can talk on.")
                .font(W.text(16)).foregroundStyle(W.muted).multilineTextAlignment(.center)
            Button("Invite friends", action: openFriends)
                .buttonStyle(PrimaryButtonStyle())
                .padding(.top, 4)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(W.card, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    private func sectionTitle(_ title: String, action: (String, () -> Void)? = nil) -> some View {
        HStack {
            Text(title).font(W.text(20, .heavy)).foregroundStyle(W.ink)
            Spacer()
            if let action {
                Button(action.0, action: action.1).font(W.text(15, .bold)).foregroundStyle(W.signal)
            }
        }
    }
}

private struct ChannelTile: View {
    let friend: Profile
    @Environment(VoiceStore.self) private var voice

    var body: some View {
        let unplayed = voice.unplayedCount(from: friend.id)
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                AvatarView(name: friend.name, color: friend.color, size: 50)
                Spacer()
                if unplayed > 0 {
                    Text("\(unplayed)")
                        .font(W.text(13, .heavy)).foregroundStyle(.white)
                        .padding(.horizontal, 9).padding(.vertical, 4)
                        .background(W.signal, in: Capsule())
                }
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(friend.name).font(W.text(17, .bold)).foregroundStyle(W.ink).lineLimit(1)
                Text(subtitle).font(W.text(13)).foregroundStyle(W.muted).lineLimit(1)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(W.card, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(unplayed > 0 ? W.signal : .clear, lineWidth: 2)
        )
    }

    private var subtitle: String {
        guard let last = voice.lastMessage(with: friend.id) else { return "Tap to talk" }
        let who = last.senderId == friend.id ? "" : "You · "
        return "\(who)\(last.duration.clipLength) · \(last.date.walkieShort)"
    }
}

private struct RecentRow: View {
    let message: VoiceMessage
    @Environment(AppSession.self) private var session
    @Environment(FriendsStore.self) private var friends
    @Environment(VoiceStore.self) private var voice

    var body: some View {
        let me = session.me?.id
        let peer = me.flatMap { friends.friend(message.peer(of: $0)) }
        let incoming = message.senderId != me
        let isPlaying = voice.audio.playingId == message.id

        Button {
            Task { await voice.play(message) }
        } label: {
            HStack(spacing: 14) {
                AvatarView(name: peer?.name ?? "?", color: peer?.color ?? "signal", size: 42)
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Image(systemName: incoming ? "arrow.down.left" : "arrow.up.right")
                            .font(.system(size: 11, weight: .heavy))
                            .foregroundStyle(incoming ? W.signal : W.muted)
                        Text(peer?.name ?? "Someone").font(W.text(16, .bold)).foregroundStyle(W.ink)
                        if incoming && message.playedAt == nil {
                            Circle().fill(W.signal).frame(width: 7, height: 7)
                        }
                    }
                    Text("\(message.duration.clipLength) · \(message.date.walkieShort)")
                        .font(W.text(13)).foregroundStyle(W.muted)
                }
                Spacer()
                Image(systemName: isPlaying ? "stop.circle.fill" : "play.circle.fill")
                    .font(.system(size: 30))
                    .foregroundStyle(isPlaying ? W.signal : W.ink)
            }
            .padding(.horizontal, 14).padding(.vertical, 12)
        }
        .buttonStyle(.plain)
    }
}
