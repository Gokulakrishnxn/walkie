import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct DemoTabs: View {
    @Environment(DemoStore.self) private var store

    var body: some View {
        @Bindable var store = store
        TabView(selection: $store.tab) {
            Tab("Home", systemImage: "house.fill", value: DemoStore.Tab.home) {
                HomeScreen()
            }
            .badge(store.unreadTotal)
            Tab("Talk", systemImage: "mic.fill", value: DemoStore.Tab.talk) {
                TalkScreen()
            }
            Tab("Friends", systemImage: "person.2.fill", value: DemoStore.Tab.friends) {
                FriendsScreen()
            }
            Tab("Profile", systemImage: "person.crop.circle.fill", value: DemoStore.Tab.profile) {
                NavigationStack { ProfileScreen() }
            }
        }
        .tint(W.signal)
    }
}

// MARK: - Home

struct HomeScreen: View {
    @Environment(DemoStore.self) private var store
    @State private var query = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                header
                list.padding(.top, 8)
            }
            .padding(.bottom, 24)
        }
        .refreshable { await store.refresh() }
        .ignoresSafeArea(edges: .top)
        .background(W.night.ignoresSafeArea())
        .toolbarBackground(W.night, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
        .toolbarColorScheme(.dark, for: .tabBar)
    }

    private var firstName: String { store.name.split(separator: " ").first.map(String.init) ?? "there" }

    private var header: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass").font(.system(size: 15, weight: .semibold))
                    TextField("", text: $query, prompt: Text("Search…").foregroundStyle(.white.opacity(0.75)))
                        .font(.system(size: 15, weight: .medium))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 14).frame(width: 170, height: 40)
                .background(.white.opacity(0.22), in: Capsule())
                Spacer()
                Button { store.tab = .profile } label: {
                    MyAvatar(size: 40).overlay(Circle().stroke(.white.opacity(0.7), lineWidth: 2))
                }
                .buttonStyle(SpringPress())
                .accessibilityLabel("Your profile")
            }
            .enter()

            Text("Hey \(firstName),\nlet's stay connected")
                .font(.system(size: 38, weight: .bold)).tracking(-1.4)
                .foregroundStyle(.white)
                .lineSpacing(-4)
                .shadow(color: .black.opacity(0.08), radius: 8, y: 2)
                .padding(.top, 34)
                .enter(0.08)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 14) {
                    Button { store.tab = .friends } label: {
                        VStack(spacing: 8) {
                            Image(systemName: "plus").font(.system(size: 22, weight: .light)).foregroundStyle(.white)
                                .frame(width: 70, height: 70)
                                .background(.white.opacity(0.18), in: Circle())
                                .overlay(Circle().stroke(.white.opacity(0.35), lineWidth: 1))
                            Text("Add").font(.system(size: 13, weight: .medium)).foregroundStyle(.white)
                        }
                    }
                    .buttonStyle(SpringPress())
                    ForEach(Array(store.friends.enumerated()), id: \.element.id) { i, f in
                        Button { store.open(f) } label: {
                            VStack(spacing: 8) {
                                InitialAvatar(friend: f, size: 66)
                                    .padding(2)
                                    .overlay(Circle().stroke(f.unread > 0 ? .white : .white.opacity(0.35), lineWidth: f.unread > 0 ? 2.5 : 1))
                                Text(f.name).font(.system(size: 13, weight: .medium)).foregroundStyle(.white)
                            }
                        }
                        .buttonStyle(SpringPress())
                        .popIn(0.15 + Double(i) * 0.05)
                        .scrollFade()
                    }
                }
                .padding(.horizontal, 20)
            }
            .padding(.horizontal, -20)
            .padding(.top, 26)
        }
        .padding(.horizontal, 20)
        .padding(.top, 64)
        .padding(.bottom, 24)
        .background {
            Stretchy {
                AuroraBackground()
                    .clipShape(UnevenRoundedRectangle(bottomLeadingRadius: 34, bottomTrailingRadius: 34, style: .continuous))
            }
        }
    }

    private var list: some View {
        VStack(spacing: 0) {
            if store.unreadTotal > 0 {
                Button {
                    if let f = store.friends.first(where: { $0.unread > 0 }) { store.open(f) }
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "play.fill").font(.system(size: 12, weight: .bold))
                        Text("Play \(store.unreadTotal) new clips").font(.system(size: 15, weight: .semibold))
                            .contentTransition(.numericText(value: Double(store.unreadTotal)))
                        Spacer()
                        Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).opacity(0.5)
                    }
                    .foregroundStyle(W.ink)
                    .padding(.horizontal, 16).frame(height: 48)
                    .background(W.lime, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(SpringPress())
                .padding(.horizontal, 20).padding(.top, 14).padding(.bottom, 6)
                .enter(0.2)
            }
            ForEach(Array(store.friends.enumerated()), id: \.element.id) { i, f in
                Button { store.open(f) } label: { row(f) }
                    .buttonStyle(SpringPress())
                    .enter(0.24 + Double(i) * 0.05)
                    .scrollFade()
            }
        }
    }

    private func row(_ f: DemoFriend) -> some View {
        HStack(spacing: 14) {
            InitialAvatar(friend: f, size: 56)
                .overlay(alignment: .bottomTrailing) {
                    if f.online { LiveDot(size: 11).overlay(Circle().stroke(W.night, lineWidth: 2.5)) }
                }
            VStack(alignment: .leading, spacing: 3) {
                Text(f.name).font(.system(size: 18, weight: .semibold)).foregroundStyle(.white)
                HStack(spacing: 6) {
                    Image(systemName: "waveform").font(.system(size: 12, weight: .semibold))
                    Text(f.unread > 0 ? "\(f.unread) new · \(f.lastLength.clipLength)" : "Clip · \(f.lastLength.clipLength)")
                }
                .font(.system(size: 14, weight: .regular))
                .foregroundStyle(f.unread > 0 ? .white.opacity(0.85) : .white.opacity(0.5))
            }
            Spacer(minLength: 0)
            VStack(alignment: .trailing, spacing: 6) {
                Text(f.note).font(.system(size: 12, weight: .regular)).foregroundStyle(.white.opacity(0.45))
                if f.unread > 0 {
                    Text("\(f.unread)").font(.system(size: 12, weight: .bold)).foregroundStyle(W.ink)
                        .contentTransition(.numericText(value: Double(f.unread)))
                        .frame(minWidth: 22, minHeight: 22)
                        .background(.white, in: Capsule())
                } else {
                    Color.clear.frame(width: 22, height: 22)
                }
            }
        }
        .padding(.horizontal, 20).padding(.vertical, 10)
        .contentShape(Rectangle())
    }
}

/// A slowly drifting mint → lavender → pink wash, like the references' hero headers.
struct AuroraBackground: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 20, paused: reduceMotion)) { tl in
            let t = tl.date.timeIntervalSinceReferenceDate
            MeshGradient(width: 3, height: 3, points: [
                [0, 0], [0.5, 0], [1, 0],
                [0, 0.5], [Float(0.5 + 0.12 * sin(t * 0.5)), Float(0.5 + 0.1 * cos(t * 0.4))], [1, 0.5],
                [0, 1], [0.5, 1], [1, 1]
            ], colors: [
                W.mint, Color(hex: 0x9FB8D8), W.lavender,
                Color(hex: 0x8FC9C0), W.lavender, Color(hex: 0xB9A3D9),
                Color(hex: 0x9DB7C9), Color(hex: 0xA79BCF), W.blush
            ])
        }
    }
}

// MARK: - Talk

/// A live room with one friend: who's on air, the clip thread, reactions and a hold-to-talk mic.
struct TalkScreen: View {
    @Environment(DemoStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pressing = false
    @State private var started: Date?
    @State private var micDenied = false
    @State private var floats: [FloatingReaction] = []

    private let soft = Color.white.opacity(0.55)
    private let reactions = ["👍", "❤️", "😂", "👋", "🙏"]

    var body: some View {
        let friend = store.channel
        let playingIncoming = store.channelClips.contains { $0.id == store.playingClip && !$0.mine }

        ZStack(alignment: .bottom) {
            W.night.ignoresSafeArea()

            VStack(spacing: 0) {
                header.padding(.horizontal, 20).enter()
                channelRow.padding(.top, 14).enter(0.05)
                liveCard(friend, friendSpeaking: playingIncoming)
                    .padding(.horizontal, 16).padding(.top, 16).enter(0.1)
                thread(friend)
                reactionBar.padding(.bottom, 12)
                controls(friend).padding(.bottom, 10)
            }

            ForEach(floats) { f in
                FloatingEmoji(item: f) { floats.removeAll { $0.id == f.id } }
            }
            .allowsHitTesting(false)
        }
        .toolbarBackground(W.night, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
        .toolbarColorScheme(.dark, for: .tabBar)
    }

    // MARK: Header and channels

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Talk").font(.walkie(34, .bold)).foregroundStyle(.white)
                Text("\(store.friends.filter(\.online).count) people on air").font(.walkie(14, .medium)).foregroundStyle(soft)
            }
            Spacer()
            Button {} label: {
                Image(systemName: "bell").font(.system(size: 17, weight: .medium)).foregroundStyle(.white)
                    .symbolEffect(.bounce, value: store.unreadTotal)
                    .frame(width: 44, height: 44).background(.white.opacity(0.1), in: Circle())
                    .overlay(alignment: .topTrailing) {
                        if store.unreadTotal > 0 { Circle().fill(W.lime).frame(width: 9, height: 9).offset(x: -9, y: 9) }
                    }
            }
            .buttonStyle(SpringPress())
            .accessibilityLabel("Notifications")
        }
    }

    private var channelRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 14) {
                ForEach(store.friends) { f in
                    let on = f.id == store.channelId
                    Button {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            store.stopPlayback()
                            store.channelId = f.id
                        }
                    } label: {
                        VStack(spacing: 6) {
                            InitialAvatar(friend: f, size: 56)
                                .clipShape(Circle())
                                .padding(3)
                                .overlay(Circle().stroke(on ? W.lime : .white.opacity(0.12), lineWidth: on ? 2.5 : 1))
                                .overlay(alignment: .bottomTrailing) {
                                    if f.online { Circle().fill(W.live).frame(width: 13, height: 13).overlay(Circle().stroke(W.night, lineWidth: 2.5)) }
                                }
                                .scaleEffect(on ? 1 : 0.92)
                            Text(f.name).font(.walkie(12, on ? .bold : .medium)).foregroundStyle(on ? .white : soft)
                        }
                    }
                    .buttonStyle(SpringPress())
                    .accessibilityLabel("\(f.name)\(f.online ? ", online" : "")")
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
            .padding(.horizontal, 20)
        }
    }

    // MARK: Live card

    private func liveCard(_ friend: DemoFriend, friendSpeaking: Bool) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Channel").font(.walkie(13, .medium)).foregroundStyle(W.ink.opacity(0.55))
                    Text(friend.name).font(.walkie(28, .bold)).foregroundStyle(W.ink)
                        .contentTransition(.opacity)
                }
                Spacer()
                HStack(spacing: 6) {
                    LiveDot(color: pressing ? W.lavender : W.lime, size: 7)
                    Text(pressing ? "On air" : "Live").font(.walkie(13, .bold))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 12).frame(height: 30)
                .background(W.ink, in: Capsule())
            }

            HStack(spacing: 14) {
                person(label: "You", state: pressing ? "Speaking" : "Listening", speaking: pressing) { MyAvatar(size: 52) }
                person(label: friend.name, state: friendSpeaking ? "Speaking" : (friend.online ? "Listening" : "Away"), speaking: friendSpeaking) {
                    InitialAvatar(friend: friend, size: 52).clipShape(Circle())
                }
                Spacer(minLength: 0)
                VStack(alignment: .trailing, spacing: 6) {
                    DancingBars(count: 9, active: pressing || friendSpeaking, color: W.ink, maxHeight: 26, barWidth: 3, spacing: 3)
                    TimelineView(.periodic(from: .now, by: 1)) { _ in
                        Text(pressing ? Date.now.timeIntervalSince(started ?? .now).clipLength : "0:00")
                            .font(.walkie(15, .bold)).monospacedDigit().foregroundStyle(W.ink)
                    }
                }
            }
        }
        .padding(18)
        .background(W.lime, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: pressing)
    }

    private func person<A: View>(label: String, state: String, speaking: Bool, @ViewBuilder avatar: () -> A) -> some View {
        HStack(spacing: 10) {
            avatar()
                .padding(2)
                .overlay(Circle().stroke(W.ink, lineWidth: speaking ? 2 : 0))
                .scaleEffect(speaking && !reduceMotion ? 1.06 : 1)
            VStack(alignment: .leading, spacing: 1) {
                Text(label).font(.walkie(15, .bold)).lineLimit(1)
                Text(state).font(.walkie(12, .medium)).opacity(0.6)
            }
            .foregroundStyle(W.ink)
        }
    }

    // MARK: Clip thread

    private func thread(_ friend: DemoFriend) -> some View {
        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                VStack(spacing: 10) {
                    Text("Today").font(.walkie(12, .medium)).foregroundStyle(soft)
                        .padding(.horizontal, 10).frame(height: 24)
                        .background(.white.opacity(0.08), in: Capsule())
                        .padding(.bottom, 4)
                    ForEach(store.channelClips) { clip in
                        bubble(clip, friend: friend)
                            .id(clip.id)
                            .transition(.asymmetric(insertion: .move(edge: .bottom).combined(with: .opacity), removal: .opacity))
                    }
                }
                .padding(.horizontal, 16).padding(.vertical, 14)
            }
            .clipped()
            .onAppear { scrollToEnd(proxy, animated: false) }
            .onChange(of: store.channelId) { scrollToEnd(proxy, animated: false) }
            .onChange(of: store.channelClips.count) { scrollToEnd(proxy, animated: true) }
        }
    }

    private func scrollToEnd(_ proxy: ScrollViewProxy, animated: Bool) {
        guard let last = store.channelClips.last?.id else { return }
        if animated { withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) { proxy.scrollTo(last, anchor: .bottom) } }
        else { proxy.scrollTo(last, anchor: .bottom) }
    }

    @ViewBuilder
    private func bubble(_ clip: DemoClip, friend: DemoFriend) -> some View {
        if let emoji = clip.emoji {
            emojiBubble(emoji, mine: clip.mine, friend: friend)
        } else {
            clipBubble(clip, friend: friend)
        }
    }

    private func emojiBubble(_ emoji: String, mine: Bool, friend: DemoFriend) -> some View {
        HStack(alignment: .bottom, spacing: 8) {
            if mine { Spacer() } else { InitialAvatar(friend: friend, size: 30).clipShape(Circle()) }
            Text(emoji).font(.system(size: 54))
                .accessibilityLabel(mine ? "You sent \(emoji)" : "\(friend.name) sent \(emoji)")
            if !mine { Spacer() }
        }
    }

    private func clipBubble(_ clip: DemoClip, friend: DemoFriend) -> some View {
        let playing = store.playingClip == clip.id
        let ink = Color(hex: 0x0B0B0F)
        return HStack(alignment: .bottom, spacing: 8) {
            if clip.mine { Spacer(minLength: 56) }
            else { InitialAvatar(friend: friend, size: 30).clipShape(Circle()) }

            HStack(spacing: 10) {
                Button { store.togglePlay(clip) } label: {
                    Image(systemName: playing ? "pause.fill" : "play.fill")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(clip.mine ? .white : ink)
                        .frame(width: 34, height: 34)
                        .background(clip.mine ? ink : .white, in: Circle())
                        .contentTransition(.symbolEffect(.replace))
                }
                .buttonStyle(SpringPress())
                .accessibilityLabel(playing ? "Pause clip" : "Play \(clip.mine ? "your" : friend.name + "'s") clip")

                ClipWave(seed: clip.id.hashValue, progress: playing ? store.playProgress : 0,
                         base: clip.mine ? ink.opacity(0.3) : .white.opacity(0.3),
                         fill: clip.mine ? ink : .white)
                    .frame(width: 110, height: 26)

                Text(clip.duration.clipLength).font(.walkie(12, .medium)).monospacedDigit()
                    .foregroundStyle(clip.mine ? ink.opacity(0.6) : soft)
            }
            .padding(.leading, 6).padding(.trailing, 14).padding(.vertical, 6)
            .background {
                if clip.mine {
                    UnevenRoundedRectangle(topLeadingRadius: 22, bottomLeadingRadius: 22, bottomTrailingRadius: 6, topTrailingRadius: 22, style: .continuous)
                        .fill(W.aurora)
                } else {
                    UnevenRoundedRectangle(topLeadingRadius: 22, bottomLeadingRadius: 6, bottomTrailingRadius: 22, topTrailingRadius: 22, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .overlay(UnevenRoundedRectangle(topLeadingRadius: 22, bottomLeadingRadius: 6, bottomTrailingRadius: 22, topTrailingRadius: 22, style: .continuous)
                            .stroke(.white.opacity(0.1), lineWidth: 1))
                }
            }
            .environment(\.colorScheme, .dark)

            if !clip.mine { Spacer(minLength: 56) }
        }
    }

    // MARK: Reactions and controls

    private var reactionBar: some View {
        HStack(spacing: 4) {
            ForEach(Array(reactions.enumerated()), id: \.offset) { i, emoji in
                Button { react(emoji, index: i) } label: {
                    Text(emoji).font(.system(size: 24)).frame(width: 46, height: 42)
                }
                .buttonStyle(SpringPress())
                .accessibilityLabel("React \(emoji)")
            }
        }
        .padding(.horizontal, 6)
        .background(.white.opacity(0.08), in: Capsule())
        .overlay(Capsule().stroke(.white.opacity(0.08), lineWidth: 1))
    }

    private func react(_ emoji: String, index: Int) {
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        #endif
        withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) { store.sendEmoji(emoji) }
        guard !reduceMotion else { return }
        floats.append(FloatingReaction(emoji: emoji, x: CGFloat(index - 2) * 50 + .random(in: -10...10)))
    }

    private func controls(_ friend: DemoFriend) -> some View {
        HStack {
            roundButton("gobackward", label: "Replay latest") {
                if let clip = store.latestClip { store.togglePlay(clip) }
            }
            Spacer()
            mic(friend)
            Spacer()
            roundButton(store.output == 0 ? "speaker.wave.2.fill" : "ear", label: store.output == 0 ? "Speaker on" : "Earpiece") {
                withAnimation(.snappy) { store.output = store.output == 0 ? 1 : 0 }
            }
        }
        .padding(.horizontal, 36)
        .overlay(alignment: .top) {
            Text(micDenied ? "Allow the microphone in Settings to talk" : (pressing ? "Release to send" : "Hold to talk"))
                .font(.walkie(12, .medium)).foregroundStyle(soft)
                .offset(y: -18)
                .contentTransition(.opacity)
        }
        .padding(.top, 20)
    }

    private func roundButton(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(.system(size: 19, weight: .medium)).foregroundStyle(.white)
                .frame(width: 56, height: 56)
                .background(.white.opacity(0.1), in: Circle())
                .contentTransition(.symbolEffect(.replace))
        }
        .buttonStyle(SpringPress())
        .accessibilityLabel(label)
    }

    private func mic(_ friend: DemoFriend) -> some View {
        ZStack {
            if pressing && !reduceMotion {
                TimelineView(.animation) { tl in
                    let t = tl.date.timeIntervalSinceReferenceDate
                    ZStack {
                        ForEach(0..<3, id: \.self) { i in
                            let phase = (t / 1.4 + Double(i) / 3).truncatingRemainder(dividingBy: 1)
                            Circle().fill(W.lavender)
                                .frame(width: 88, height: 88)
                                .scaleEffect(1 + phase * 0.9)
                                .opacity(0.5 * (1 - phase))
                        }
                    }
                }
            }
            Circle()
                .fill(pressing ? W.lavender : .white)
                .frame(width: 88, height: 88)
                .overlay(Image(systemName: "mic.fill").font(.system(size: 30, weight: .medium)).foregroundStyle(pressing ? .white : W.ink))
                .shadow(color: (pressing ? W.lavender : .white).opacity(0.35), radius: 20, y: 6)
                .breathe(!pressing)
                .scaleEffect(pressing ? 0.92 : 1)
                .animation(.spring(response: 0.25, dampingFraction: 0.55), value: pressing)
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { _ in if !pressing && store.tab == .talk { begin() } }
                        .onEnded { _ in end() }
                )
                .accessibilityLabel("Hold to talk to \(friend.name)")
                .accessibilityAddTraits(.isButton)
        }
        .frame(width: 150, height: 96)
    }

    private func begin() {
        pressing = true
        started = .now
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        #endif
        Task {
            let ok = await store.startTalking()
            micDenied = !ok
            if !pressing { store.stopTalking() }
        }
    }

    private func end() {
        guard pressing else { return }
        pressing = false
        started = nil
        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) { store.stopTalking() }
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        #endif
    }
}

/// Static waveform for a clip bubble; bars fill left to right as it plays.
private struct ClipWave: View {
    let seed: Int
    var progress: Double
    var base: Color
    var fill: Color

    var body: some View {
        GeometryReader { g in
            let count = 22
            let gap: CGFloat = 2.5
            let w = (g.size.width - gap * CGFloat(count - 1)) / CGFloat(count)
            HStack(spacing: gap) {
                ForEach(0..<count, id: \.self) { i in
                    let s = Double(abs(seed % 97)) * 0.13
                    let h = 0.25 + 0.75 * abs(sin(Double(i) * 0.9 + s) * cos(Double(i) * 0.37 + s * 0.5))
                    Capsule()
                        .fill(Double(i) / Double(count) < progress ? fill : base)
                        .frame(width: w, height: max(3, g.size.height * h))
                }
            }
            .frame(maxHeight: .infinity)
        }
        .accessibilityHidden(true)
    }
}

private struct FloatingReaction: Identifiable {
    let id = UUID()
    let emoji: String
    let x: CGFloat
}

/// An emoji that drifts up from the reaction bar and fades out.
private struct FloatingEmoji: View {
    let item: FloatingReaction
    let done: () -> Void
    @State private var up = false

    var body: some View {
        Text(item.emoji).font(.system(size: 38))
            .offset(x: item.x + (up ? .random(in: -24...24) : 0), y: up ? -360 : -150)
            .scaleEffect(up ? 1.3 : 0.6)
            .opacity(up ? 0 : 1)
            .onAppear {
                withAnimation(.easeOut(duration: 1.3)) { up = true }
                Task { try? await Task.sleep(for: .seconds(1.35)); done() }
            }
    }
}

// MARK: - Friends

struct FriendsScreen: View {
    @Environment(DemoStore.self) private var store
    @State private var number = ""
    @State private var copied = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text("Friends").font(.walkie(32, .black)).foregroundStyle(W.ink).enter()

                VStack(alignment: .leading, spacing: 0) {
                    Text("Invite with a link").font(.walkie(19, .black))
                    Text("Anyone who opens your link joins your channels instantly.")
                        .font(.walkie(14, .bold)).foregroundStyle(.white.opacity(0.9)).padding(.top, 2)
                    Text(store.inviteLink).font(.walkie(16, .black))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 12).padding(.vertical, 10)
                        .background(.white.opacity(0.16), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .padding(.top, 14)
                    HStack(spacing: 10) {
                        Button {
                            #if canImport(UIKit)
                            UIPasteboard.general.string = "https://" + store.inviteLink
                            #endif
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { copied = true }
                        } label: {
                            Label(copied ? "Copied" : "Copy link", systemImage: copied ? "checkmark" : "doc.on.doc")
                                .font(.walkie(16, .black)).foregroundStyle(W.ink)
                                .frame(maxWidth: .infinity, minHeight: 46)
                                .background(.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .contentTransition(.symbolEffect(.replace))
                        }
                        .buttonStyle(SpringPress())
                        ShareLink(item: URL(string: "https://" + store.inviteLink)!) {
                            Label("Share", systemImage: "square.and.arrow.up")
                                .font(.walkie(16, .black)).foregroundStyle(.white)
                                .frame(maxWidth: .infinity, minHeight: 46)
                                .background(W.ink, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        .buttonStyle(SpringPress())
                    }
                    .padding(.top, 10)
                }
                .foregroundStyle(.white)
                .padding(18)
                .background(AuroraBackground().clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous)))
                .shadow(color: W.lavender.opacity(0.45), radius: 20, y: 12)
                .padding(.top, 16)
                .enter(0.06)

                SectionLabel("Add by phone number").padding(.top, 20)
                HStack(spacing: 8) {
                    HStack(spacing: 8) {
                        Text(store.countryCode).font(.walkie(16, .heavy)).foregroundStyle(W.muted)
                        TextField("Their number", text: $number).font(.walkie(17, .bold)).phoneNumberInput()
                    }
                    .padding(.horizontal, 14).frame(height: 52)
                    .background(.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(W.line, lineWidth: 1.5))
                    Button {
                        withAnimation(.spring(response: 0.45, dampingFraction: 0.75)) { store.add(number: number) }
                        number = ""
                    } label: {
                        Text("Add").font(.walkie(16, .black)).foregroundStyle(.white)
                            .padding(.horizontal, 20).frame(height: 52)
                            .background(W.ink, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .buttonStyle(SpringPress())
                }
                .padding(.top, 8).enter(0.14)

                HStack(alignment: .firstTextBaseline) {
                    Text("Your friends").font(.walkie(20, .black)).foregroundStyle(W.ink)
                    Spacer()
                    Text("\(store.friends.count) \(store.friends.count == 1 ? "friend" : "friends")")
                        .font(.walkie(14, .heavy)).foregroundStyle(W.muted)
                        .contentTransition(.numericText())
                }
                .padding(.top, 22)

                VStack(spacing: 0) {
                    ForEach(store.friends) { f in
                        HStack(spacing: 12) {
                            InitialAvatar(friend: f, size: 40)
                            VStack(alignment: .leading, spacing: 1) {
                                Text(f.name).font(.walkie(16, .heavy)).foregroundStyle(W.ink)
                                Text(f.phone).font(.walkie(13, .bold)).foregroundStyle(W.muted)
                            }
                            Spacer()
                            Button {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) { store.remove(f) }
                            } label: {
                                Image(systemName: "xmark").font(.system(size: 15, weight: .bold)).foregroundStyle(W.muted)
                                    .frame(width: 44, height: 44)
                            }
                            .accessibilityLabel("Remove \(f.name)")
                        }
                        .padding(.leading, 14).padding(.trailing, 4).padding(.vertical, 6)
                        .transition(.asymmetric(insertion: .move(edge: .top).combined(with: .opacity), removal: .move(edge: .trailing).combined(with: .opacity)))
                        if f.id != store.friends.last?.id { Divider().padding(.leading, 66) }
                    }
                }
                .background(.white, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                .padding(.top, 10)
                .enter(0.22)
            }
            .padding(.horizontal, 20).padding(.top, 8).padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .refreshable { await store.refresh() }
        .background(W.bg.ignoresSafeArea())
    }
}
