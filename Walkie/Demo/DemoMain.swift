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

/// A live walkie-talkie channel with one friend. Nothing is saved as a message:
/// hold the button and your voice goes out; when they hold theirs, you hear them.
/// Half duplex, like a real radio: one person talks at a time.
struct TalkScreen: View {
    @Environment(DemoStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pressing = false
    @State private var locked = false
    @State private var started: Date?
    @State private var micDenied = false

    private let soft = Color.white.opacity(0.55)

    private enum Air { case clear, away, incoming, sending }

    private func air(_ friend: DemoFriend) -> Air {
        if pressing { return .sending }
        if store.speaker == friend.id { return .incoming }
        return friend.online ? .clear : .away
    }

    var body: some View {
        let friend = store.channel
        let state = air(friend)

        ZStack(alignment: .bottom) {
            W.night.ignoresSafeArea()

            VStack(spacing: 0) {
                header.padding(.horizontal, 20).enter()
                channelRow.padding(.top, 12).enter(0.05)
                Spacer(minLength: 8)
                radio(friend, state: state).enter(0.1)
                Spacer(minLength: 8)
                controls(friend, state: state).padding(.top, 8).padding(.bottom, 12).enter(0.15)
            }
        }
        .toolbarBackground(W.night, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
        .toolbarColorScheme(.dark, for: .tabBar)
        // Demo only: the friend on the channel keys up now and then.
        .task(id: store.channelId) {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(.random(in: 6...10)))
                guard !Task.isCancelled, store.tab == .talk, !pressing, store.channel.online else { continue }
                await store.receive(from: store.channelId, seconds: .random(in: 2.5...4.5))
            }
        }
        .onChange(of: store.tab) { _, tab in if tab != .talk { end() } }
    }

    // MARK: Header and channels

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Talk").font(.walkie(34, .bold)).foregroundStyle(.white)
                Text("\(store.friends.filter(\.online).count) friends on air").font(.walkie(14, .medium)).foregroundStyle(soft)
                    .contentTransition(.numericText())
            }
            Spacer()
            HStack(spacing: 6) {
                Image(systemName: "antenna.radiowaves.left.and.right")
                    .font(.system(size: 13, weight: .semibold))
                    .symbolEffect(.variableColor.iterative, options: .repeating, isActive: !reduceMotion)
                Text("Connected").font(.walkie(13, .semibold))
            }
            .foregroundStyle(W.lime)
            .padding(.horizontal, 12).frame(height: 34)
            .background(W.lime.opacity(0.12), in: Capsule())
            .accessibilityElement(children: .combine)
        }
    }

    private var channelRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 14) {
                ForEach(store.friends) { f in
                    let on = f.id == store.channelId
                    Button {
                        guard !pressing else { return }
                        #if canImport(UIKit)
                        UISelectionFeedbackGenerator().selectionChanged()
                        #endif
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) { store.switchChannel(to: f.id) }
                    } label: {
                        VStack(spacing: 6) {
                            InitialAvatar(friend: f, size: 50)
                                .clipShape(Circle())
                                .padding(3)
                                .overlay(Circle().stroke(on ? W.lime : .white.opacity(0.12), lineWidth: on ? 2.5 : 1))
                                .overlay(alignment: .bottomTrailing) {
                                    if f.online { Circle().fill(W.live).frame(width: 12, height: 12).overlay(Circle().stroke(W.night, lineWidth: 2.5)) }
                                }
                                .scaleEffect(on ? 1 : 0.92)
                                .opacity(f.online || on ? 1 : 0.55)
                            Text(f.name).font(.walkie(12, on ? .bold : .medium)).foregroundStyle(on ? .white : soft)
                        }
                    }
                    .buttonStyle(SpringPress())
                    .accessibilityLabel("Channel with \(f.name)\(f.online ? ", on air" : ", away")")
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
            .padding(.horizontal, 20)
        }
    }

    // MARK: Radio display

    private func radio(_ friend: DemoFriend, state: Air) -> some View {
        let tint: Color = switch state {
        case .sending: W.lavender
        case .incoming: W.lime
        case .clear, .away: .white
        }
        let active = state == .sending || state == .incoming

        return VStack(spacing: 0) {
            ZStack {
                RadioRings(color: tint, active: active)
                Group {
                    if state == .sending { MyAvatar(size: 128) }
                    else { InitialAvatar(friend: friend, size: 128).clipShape(Circle()) }
                }
                .padding(4)
                .overlay(Circle().stroke(active ? tint : .white.opacity(0.15), lineWidth: active ? 3 : 1))
                .saturation(state == .away ? 0.2 : 1)
                .opacity(state == .away ? 0.6 : 1)
                .scaleEffect(active && !reduceMotion ? 1.04 : 1)
                .transition(.scale(scale: 0.85).combined(with: .opacity))
                .id(state == .sending)
            }
            .frame(width: 300, height: 250)

            Text(title(friend, state))
                .font(.walkie(26, .bold)).foregroundStyle(.white)
                .contentTransition(.opacity)
                .padding(.top, 4)

            Group {
                if active {
                    HStack(spacing: 10) {
                        DancingBars(count: 14, active: true, color: tint, maxHeight: 22, barWidth: 3, spacing: 3)
                        TimelineView(.periodic(from: .now, by: 1)) { _ in
                            let since = state == .sending ? started : store.speakerSince
                            Text(Date.now.timeIntervalSince(since ?? .now).clipLength)
                                .font(.walkie(15, .semibold)).monospacedDigit().foregroundStyle(tint)
                        }
                    }
                    .transition(.opacity)
                } else {
                    Text(subtitle(friend, state))
                        .font(.walkie(15, .medium)).foregroundStyle(soft)
                        .transition(.opacity)
                }
            }
            .frame(height: 26)
            .padding(.top, 6)
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: state)
        .accessibilityElement(children: .combine)
    }

    private func title(_ friend: DemoFriend, _ state: Air) -> String {
        switch state {
        case .sending: "You're on air"
        case .incoming: "\(friend.name) is talking"
        case .clear: "Channel clear"
        case .away: "\(friend.name) is away"
        }
    }

    private func subtitle(_ friend: DemoFriend, _ state: Air) -> String {
        switch state {
        case .away: "They'll hear you when they're back"
        default: "\(friend.name) is listening"
        }
    }

    // MARK: Controls

    private func controls(_ friend: DemoFriend, state: Air) -> some View {
        let busy = state == .incoming
        return VStack(spacing: 14) {
            Text(hint(friend, busy: busy))
                .font(.walkie(13, .medium)).foregroundStyle(soft)
                .contentTransition(.opacity)
            HStack {
                roundButton(locked ? "lock.fill" : "lock.open", label: locked ? "Unlock talk" : "Lock to talk hands-free", on: locked) {
                    if locked { end() } else if !busy { locked = true; begin() }
                }
                Spacer()
                pushToTalk(friend, busy: busy)
                Spacer()
                roundButton(store.output == 0 ? "speaker.wave.2.fill" : "ear", label: store.output == 0 ? "Speaker on" : "Earpiece", on: false) {
                    withAnimation(.snappy) { store.output = store.output == 0 ? 1 : 0 }
                }
            }
            .padding(.horizontal, 30)
        }
    }

    private func hint(_ friend: DemoFriend, busy: Bool) -> String {
        if micDenied { return "Allow the microphone in Settings to talk" }
        if busy { return "Wait for \(friend.name) to finish" }
        if locked { return "Locked on air · tap the lock to stop" }
        return pressing ? "Let go to stop" : "Hold to talk"
    }

    private func roundButton(_ symbol: String, label: String, on: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(.system(size: 19, weight: .medium))
                .foregroundStyle(on ? Color(hex: 0x0B0B0F) : .white)
                .frame(width: 58, height: 58)
                .background(on ? AnyShapeStyle(W.lavender) : AnyShapeStyle(.white.opacity(0.1)), in: Circle())
                .contentTransition(.symbolEffect(.replace))
        }
        .buttonStyle(SpringPress())
        .accessibilityLabel(label)
    }

    private func pushToTalk(_ friend: DemoFriend, busy: Bool) -> some View {
        let ink = Color(hex: 0x0B0B0F)
        return ZStack {
            Circle()
                .fill(pressing ? AnyShapeStyle(W.lavender) : AnyShapeStyle(W.gloss))
                .overlay(Circle().stroke(.white.opacity(pressing ? 0.0 : 0.18), lineWidth: 1))
                .overlay {
                    VStack(spacing: 4) {
                        Image(systemName: pressing ? "waveform" : "mic.fill")
                            .font(.system(size: 26, weight: .semibold))
                            .symbolEffect(.variableColor.iterative, options: .repeating, isActive: pressing && !reduceMotion)
                            .contentTransition(.symbolEffect(.replace))
                        Text(pressing ? "ON AIR" : "PUSH").font(.system(size: 9, weight: .heavy)).tracking(1.6)
                    }
                    .foregroundStyle(pressing ? ink : .white)
                }
                .frame(width: 96, height: 96)
                .shadow(color: (pressing ? W.lavender : .black).opacity(pressing ? 0.6 : 0.5), radius: pressing ? 24 : 12, y: 6)
                .breathe(!pressing && !busy, color: W.lavender)
                .scaleEffect(pressing ? 0.93 : 1)
                .opacity(busy ? 0.4 : 1)
                .animation(.spring(response: 0.25, dampingFraction: 0.55), value: pressing)
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { _ in if !pressing && !busy && !locked && store.tab == .talk { begin() } }
                        .onEnded { _ in if !locked { end() } }
                )
                .accessibilityLabel(busy ? "\(friend.name) is talking" : "Hold to talk to \(friend.name)")
                .accessibilityAddTraits(.isButton)
        }
        .frame(width: 130, height: 104)
    }

    private func begin() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            pressing = true
            store.transmitting = true
        }
        started = .now
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
        #endif
        Task {
            let ok = await store.startTalking()
            micDenied = !ok
            if !pressing { store.stopTalking() }
        }
    }

    private func end() {
        locked = false
        guard pressing else { return }
        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
            pressing = false
            store.transmitting = false
        }
        started = nil
        store.stopTalking()
        if store.rogerBeep { Beep.roger() }
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        #endif
        // Demo only: the friend answers back a moment later.
        let id = store.channelId
        Task {
            try? await Task.sleep(for: .seconds(1.2))
            if store.channel.online, store.tab == .talk { await store.receive(from: id, seconds: .random(in: 2...4)) }
        }
    }
}

/// Concentric radio rings: faint and still when the channel is quiet, pulsing outward
/// in the speaker's colour while someone is on air.
private struct RadioRings: View {
    var color: Color
    var active: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: !active || reduceMotion)) { tl in
            let t = tl.date.timeIntervalSinceReferenceDate
            ZStack {
                ForEach(0..<3, id: \.self) { i in
                    Circle().stroke(.white.opacity(0.07 - Double(i) * 0.015), lineWidth: 1)
                        .frame(width: 170 + CGFloat(i) * 56, height: 170 + CGFloat(i) * 56)
                }
                if active {
                    ForEach(0..<4, id: \.self) { i in
                        let phase = reduceMotion ? 0.3 : (t / 1.8 + Double(i) / 4).truncatingRemainder(dividingBy: 1)
                        Circle().fill(color.opacity(0.32 * (1 - phase)))
                            .frame(width: 136, height: 136)
                            .scaleEffect(1 + phase * 1.15)
                    }
                    Circle().fill(RadialGradient(colors: [color.opacity(0.35), .clear], center: .center, startRadius: 40, endRadius: 150))
                        .frame(width: 300, height: 300)
                }
            }
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Friends

struct FriendsScreen: View {
    @Environment(DemoStore.self) private var store
    @State private var number = ""
    @State private var copied = false
    @State private var addedNote: String?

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

                SectionLabel("Add a friend").padding(.top, 20)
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

                Button(action: pickContacts) {
                    HStack(spacing: 12) {
                        Image(systemName: "person.crop.circle.badge.plus")
                            .font(.system(size: 18, weight: .semibold)).foregroundStyle(W.ink)
                            .frame(width: 40, height: 40)
                            .background(W.lime, in: Circle())
                        VStack(alignment: .leading, spacing: 1) {
                            Text("Choose from contacts").font(.walkie(16, .heavy)).foregroundStyle(W.ink)
                            Text(addedNote ?? "Only the people you pick are added")
                                .font(.walkie(13, .bold)).foregroundStyle(addedNote == nil ? W.muted : W.live)
                                .contentTransition(.opacity)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").font(.system(size: 14, weight: .bold)).foregroundStyle(W.muted)
                    }
                    .padding(.horizontal, 12).padding(.vertical, 10)
                    .background(.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(W.line, lineWidth: 1.5))
                }
                .buttonStyle(SpringPress())
                .padding(.top, 10).enter(0.18)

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

    private func pickContacts() {
        #if canImport(UIKit)
        ContactPicker.present(countryCode: store.countryCode) { picked in
            var added = 0
            withAnimation(.spring(response: 0.45, dampingFraction: 0.75)) {
                for p in picked where store.add(name: p.name, phone: p.phone, photo: p.photo) { added += 1 }
            }
            guard !picked.isEmpty else { return }
            UINotificationFeedbackGenerator().notificationOccurred(added > 0 ? .success : .warning)
            withAnimation {
                addedNote = added == 0 ? "Already on your list"
                    : added == 1 ? "Added \(picked.first!.name.split(separator: " ").first ?? "")"
                    : "Added \(added) friends"
            }
            Task {
                try? await Task.sleep(for: .seconds(3))
                withAnimation { addedNote = nil }
            }
        }
        #endif
    }
}
