import SwiftUI
import Observation
#if canImport(UIKit)
import UIKit
import AudioToolbox
import ContactsUI
#endif

// MARK: - Demo data

/// Runs the whole app on this device with sample friends, so the design can be tried
/// without a Supabase project. Your own clips are really recorded and played back.
@MainActor @Observable
final class DemoStore {
    enum Tab: Hashable { case home, talk, friends, profile }
    enum Status: Int, CaseIterable { case onAir, busy, sleeping
        var label: String { ["On air", "Busy", "Sleeping"][rawValue] }
        var color: Color { [W.live, Color(hex: 0xE0A100), Color(hex: 0x8E5CF7)][rawValue] }
    }

    var signedIn = false
    var tab: Tab = .home

    // Profile
    var name = "Priya Sharma"
    var countryCode = "+91"
    var phone = "98765 43210"
    var avatar = AvatarArt.all[1]
    var photo: Data?
    var status: Status = .onAir

    // Friends and clips
    var friends: [DemoFriend] = DemoFriend.samples
    var channelId: DemoFriend.ID = DemoFriend.samples[0].id
    var clips: [DemoClip] = DemoFriend.samples.flatMap { f in
        [DemoClip(friendId: f.id, mine: false, duration: max(2, f.lastLength - 2), url: nil),
         DemoClip(friendId: f.id, mine: true, duration: 4, url: nil),
         DemoClip(friendId: f.id, mine: false, duration: f.lastLength, url: nil)]
    }
    private var refreshCount = 1

    // Settings
    var autoPlay = true
    var rogerBeep = true
    var notifications = true
    var doNotDisturb = false
    var output = 0
    var volume: Double = 0.8
    var theme = 2

    let audio = AudioEngine()
    let inviteLink = "walkie.app/i/K7Q2-PR"

    var channel: DemoFriend { friends.first { $0.id == channelId } ?? friends[0] }
    var unreadTotal: Int { friends.reduce(0) { $0 + $1.unread } }

    func open(_ friend: DemoFriend) {
        channelId = friend.id
        tab = .talk
    }

    func remove(_ friend: DemoFriend) {
        friends.removeAll { $0.id == friend.id }
        if channelId == friend.id, let first = friends.first { channelId = first.id }
    }

    func add(number: String) {
        let digits = number.filter(\.isNumber)
        guard digits.count >= 6 else { return }
        add(name: "New friend", phone: "\(countryCode) \(digits)")
    }

    /// Adds a friend unless someone with the same number is already on the list.
    /// Returns false for a duplicate.
    @discardableResult
    func add(name: String, phone: String, photo: Data? = nil) -> Bool {
        let digits = phone.filter(\.isNumber)
        guard digits.count >= 6 else { return false }
        if friends.contains(where: { $0.phone.filter(\.isNumber).hasSuffix(digits.suffix(8)) }) { return false }
        let palette = [Color(hex: 0xE8477C), Color(hex: 0x0FA3A3), Color(hex: 0xE0A100), Color(hex: 0xA99BD9), Color(hex: 0xA6D8CC)]
        friends.append(DemoFriend(name: name, color: palette[friends.count % palette.count],
                                  phone: phone, online: false, unread: 0,
                                  lastLength: 0, note: "Added just now", photo: photo))
        return true
    }

    // MARK: Live channel

    /// The friend whose voice is coming through the open channel right now, if any.
    var speaker: DemoFriend.ID?
    var speakerSince: Date?
    /// True while you hold the talk button (or have it locked).
    var transmitting = false

    func startTalking() async -> Bool {
        guard await audio.requestMicrophone() else { return false }
        do { try audio.startRecording(); return true } catch { return false }
    }

    func stopTalking() {
        guard let clip = audio.stopRecording() else { return }
        clips.append(DemoClip(friendId: channelId, mine: true, duration: clip.duration, url: clip.url))
    }

    /// Demo stand-in for a live transmission: `friend` talks on the channel for a few
    /// seconds. Half duplex, like a real walkie-talkie: nothing comes in while you talk.
    func receive(from id: DemoFriend.ID, seconds: Double) async {
        guard speaker == nil, !transmitting, id == channelId else { return }
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) { speaker = id; speakerSince = .now }
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
        #endif
        try? await Task.sleep(for: .seconds(seconds))
        guard speaker == id else { return }
        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) { speaker = nil; speakerSince = nil }
        if let i = friends.firstIndex(where: { $0.id == id }) { friends[i].unread = 0 }
        if rogerBeep { Beep.roger() }
    }

    func switchChannel(to id: DemoFriend.ID) {
        speaker = nil
        speakerSince = nil
        channelId = id
        if let i = friends.firstIndex(where: { $0.id == id }) { friends[i].unread = 0 }
    }

    func stopPlayback() {
        audio.stopPlayback()
        speaker = nil
    }

    /// Pull-to-refresh: in demo mode, pretend the server delivered a fresh clip
    /// from someone, bring them to the top and shuffle who's online.
    func refresh() async {
        try? await Task.sleep(for: .seconds(1.1))
        guard !friends.isEmpty else { return }
        let i = refreshCount % friends.count
        refreshCount += 1
        let length = TimeInterval(Int.random(in: 3...15))
        withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
            var f = friends.remove(at: i)
            f.unread += 1
            f.online = true
            f.lastLength = length
            f.note = "Just now"
            friends.insert(f, at: 0)
            clips.append(DemoClip(friendId: f.id, mine: false, duration: length, url: nil))
            for j in friends.indices.dropFirst() where Bool.random() { friends[j].online.toggle() }
        }
        #if canImport(UIKit)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        #endif
    }

    func signOut() {
        stopPlayback()
        tab = .home
        signedIn = false
    }
}

struct DemoFriend: Identifiable, Hashable {
    let id = UUID()
    var name: String
    var color: Color
    var phone: String
    var online: Bool
    var unread: Int
    var lastLength: TimeInterval
    var note: String
    var art: AvatarArt? = nil
    /// Picture copied from the phone's contact card, if it had one.
    var photo: Data? = nil
    var initial: String { String(name.prefix(1)) }

    static let samples: [DemoFriend] = [
        .init(name: "Mom", color: Color(hex: 0xF3E08A), phone: "+91 98400 •• •12", online: true, unread: 2, lastLength: 6, note: "Just now", art: AvatarArt.all[2]),
        .init(name: "Arjun", color: Color(hex: 0xA8E3CF), phone: "+91 99620 •• •48", online: true, unread: 1, lastLength: 12, note: "8 min ago", art: AvatarArt.all[3]),
        .init(name: "Nila", color: Color(hex: 0xC9B6F2), phone: "+44 7700 ••• 031", online: false, unread: 1, lastLength: 3, note: "20 min ago", art: AvatarArt.all[0]),
        .init(name: "Dad", color: Color(hex: 0xB9D7F5), phone: "+91 98410 •• •07", online: false, unread: 0, lastLength: 9, note: "1h ago", art: AvatarArt.all[5]),
        .init(name: "Grandma", color: Color(hex: 0xF6C9D6), phone: "+91 98404 •• •90", online: true, unread: 0, lastLength: 21, note: "Yesterday", art: AvatarArt.all[4]),
    ]
}

struct DemoClip: Identifiable, Hashable {
    let id = UUID()
    let friendId: UUID
    let mine: Bool
    let duration: TimeInterval
    let url: URL?
}

// MARK: - Illustrated avatars

enum HairStyle { case short, long, bun, curly, cap, beard }

struct AvatarArt: Identifiable, Hashable {
    let id: String
    let bg: Color, shirt: Color, skin: Color, hair: Color
    let style: HairStyle

    static let all: [AvatarArt] = [
        .init(id: "Sunny", bg: Color(hex: 0xC9B6F2), shirt: Color(hex: 0x6E5BB8), skin: Color(hex: 0xF2C29B), hair: Color(hex: 0x3B2A20), style: .short),
        .init(id: "Wave", bg: Color(hex: 0xB9D7F5), shirt: Color(hex: 0x111114), skin: Color(hex: 0xC68B5E), hair: Color(hex: 0x1E1410), style: .long),
        .init(id: "Bun", bg: Color(hex: 0xF3E08A), shirt: Color(hex: 0x111114), skin: Color(hex: 0x8D5B3A), hair: Color(hex: 0x1E1410), style: .bun),
        .init(id: "Curls", bg: Color(hex: 0xA8E3CF), shirt: Color(hex: 0x2E6B5A), skin: Color(hex: 0xE8B48A), hair: Color(hex: 0x7A4A22), style: .curly),
        .init(id: "Cap", bg: Color(hex: 0xF6C9D6), shirt: Color(hex: 0x111114), skin: Color(hex: 0xF6D1B3), hair: Color(hex: 0x0E1B2B), style: .cap),
        .init(id: "Beard", bg: Color(hex: 0xDDF2B0), shirt: Color(hex: 0x3F4A2A), skin: Color(hex: 0xB97A50), hair: Color(hex: 0x2B1D16), style: .beard),
    ]
}

/// A friendly face drawn on a 64-unit grid, so it stays crisp at any size.
struct IllustratedAvatar: View {
    let art: AvatarArt

    var body: some View {
        GeometryReader { g in
            let u = g.size.width / 64
            ZStack {
                Circle().fill(art.bg)
                Ellipse().fill(art.shirt).frame(width: 42 * u, height: 36 * u).position(x: 32 * u, y: 66 * u)
                RoundedRectangle(cornerRadius: 2 * u).fill(art.skin).frame(width: 7 * u, height: 10 * u).position(x: 32 * u, y: 44 * u)
                if art.style == .long {
                    RoundedRectangle(cornerRadius: 11 * u).fill(art.hair).frame(width: 27 * u, height: 30 * u).position(x: 32 * u, y: 36 * u)
                }
                Circle().fill(art.skin).frame(width: 22 * u).position(x: 32 * u, y: 30 * u)
                hair(u)
                Circle().fill(W.ink).frame(width: 3 * u).position(x: 28 * u, y: 30 * u)
                Circle().fill(W.ink).frame(width: 3 * u).position(x: 36 * u, y: 30 * u)
                Path { p in
                    p.move(to: CGPoint(x: 28.5 * u, y: 34.5 * u))
                    p.addQuadCurve(to: CGPoint(x: 35.5 * u, y: 34.5 * u), control: CGPoint(x: 32 * u, y: 37.5 * u))
                }
                .stroke(art.style == .beard ? .white : W.ink, style: StrokeStyle(lineWidth: 1.6 * u, lineCap: .round))
            }
            .clipShape(Circle())
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }

    @ViewBuilder private func hair(_ u: CGFloat) -> some View {
        let topCap = Circle().trim(from: 0.5, to: 1).fill(art.hair).frame(width: 25 * u, height: 25 * u).position(x: 32 * u, y: 29 * u)
        switch art.style {
        case .short, .long:
            topCap
        case .bun:
            topCap
            Circle().fill(art.hair).frame(width: 10 * u).position(x: 32 * u, y: 14 * u)
        case .curly:
            ForEach(Array([CGPoint(x: 21, y: 26), CGPoint(x: 25, y: 20), CGPoint(x: 32, y: 17), CGPoint(x: 39, y: 20), CGPoint(x: 43, y: 26)].enumerated()), id: \.offset) { _, pt in
                Circle().fill(art.hair).frame(width: 11 * u).position(x: pt.x * u, y: pt.y * u)
            }
        case .cap:
            topCap
            Capsule().fill(art.hair).frame(width: 12 * u, height: 3.5 * u).position(x: 45 * u, y: 27 * u)
        case .beard:
            Circle().trim(from: 0, to: 0.5).fill(art.hair).frame(width: 22 * u, height: 22 * u).position(x: 32 * u, y: 32 * u)
        }
    }
}

/// Your picture: an uploaded photo if there is one, otherwise the chosen illustration.
struct MyAvatar: View {
    @Environment(DemoStore.self) private var store
    var size: CGFloat

    var body: some View {
        Group {
            #if canImport(UIKit)
            if let data = store.photo, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                IllustratedAvatar(art: store.avatar)
            }
            #else
            IllustratedAvatar(art: store.avatar)
            #endif
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
    }
}

struct InitialAvatar: View {
    let friend: DemoFriend
    var size: CGFloat = 46

    var body: some View {
        if let art = friend.art {
            IllustratedAvatar(art: art).frame(width: size, height: size)
        } else if let data = friend.photo, let image = UIImage(data: data) {
            Image(uiImage: image).resizable().scaledToFill()
                .frame(width: size, height: size)
                .clipShape(Circle())
        } else {
            Text(friend.initial)
                .font(.system(size: size * 0.42, weight: .semibold))
                .foregroundStyle(W.ink)
                .frame(width: size, height: size)
                .background(friend.color, in: Circle())
        }
    }
}

// MARK: - Brand mark

/// The Walkie speech bubble with three sound bars.
struct BubbleMark: View {
    var tint: Color = W.signal

    var body: some View {
        Canvas { ctx, size in
            let u = size.width / 64
            var bubble = Path(roundedRect: CGRect(x: 6 * u, y: 10 * u, width: 52 * u, height: 38 * u), cornerRadius: 9 * u)
            bubble.move(to: CGPoint(x: 18 * u, y: 46 * u))
            bubble.addLine(to: CGPoint(x: 19 * u, y: 57 * u))
            bubble.addLine(to: CGPoint(x: 31 * u, y: 46 * u))
            bubble.closeSubpath()
            ctx.fill(bubble, with: .color(.white))
            for (x, y, h) in [(21.0, 24.0, 10.0), (30.0, 19.0, 20.0), (39.0, 24.0, 10.0)] {
                ctx.fill(Path(roundedRect: CGRect(x: x * u, y: y * u, width: 4 * u, height: h * u), cornerRadius: 2 * u), with: .color(tint))
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }
}

// MARK: - Motion

/// Slides and fades a view in after `delay`, again each time its tab comes back. Skipped when Reduce Motion is on.
struct Enter: ViewModifier {
    let delay: Double
    var y: CGFloat = 16
    @State private var shown = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .opacity(shown || reduceMotion ? 1 : 0)
            .offset(y: shown || reduceMotion ? 0 : y)
            .onAppear {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.82).delay(delay)) { shown = true }
            }
            .onDisappear {
                var t = Transaction(); t.disablesAnimations = true
                withTransaction(t) { shown = false }
            }
    }
}

/// Pops a view in with a little overshoot.
struct PopIn: ViewModifier {
    let delay: Double
    @State private var shown = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .scaleEffect(shown || reduceMotion ? 1 : 0.6)
            .opacity(shown || reduceMotion ? 1 : 0)
            .onAppear {
                withAnimation(.spring(response: 0.55, dampingFraction: 0.55).delay(delay)) { shown = true }
            }
            .onDisappear {
                var t = Transaction(); t.disablesAnimations = true
                withTransaction(t) { shown = false }
            }
    }
}

/// A slow up-and-down float, for decorative cards.
struct Bob: ViewModifier {
    var amount: CGFloat = 8
    var period: Double = 2
    var delay: Double = 0
    @State private var up = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .offset(y: up ? -amount : 0)
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.easeInOut(duration: period).repeatForever().delay(delay)) { up = true }
            }
    }
}

/// Rows ease back and shrink a little as they scroll off the top or bottom edge.
struct ScrollFade: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content.scrollTransition(.interactive(timingCurve: .easeOut)) { view, phase in
            view
                .opacity(phase.isIdentity || reduceMotion ? 1 : 0.35)
                .scaleEffect(phase.isIdentity || reduceMotion ? 1 : 0.94)
                .blur(radius: phase.isIdentity || reduceMotion ? 0 : 1.5)
        }
    }
}

/// A soft, slow "breathing" scale and glow for an idle call to action.
struct Breathe: ViewModifier {
    var active: Bool
    var color: Color = .white
    @State private var inhale = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        let on = active && !reduceMotion
        content
            .scaleEffect(on && inhale ? 1.04 : 1)
            .background {
                Circle().fill(color.opacity(on ? (inhale ? 0.22 : 0.06) : 0))
                    .scaleEffect(on && inhale ? 1.35 : 1.05)
                    .blur(radius: 10)
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 1.8).repeatForever()) { inhale = true }
            }
    }
}

/// A full-bleed header background that stretches when the scroll view is pulled down.
struct Stretchy<Background: View>: View {
    @ViewBuilder var background: Background

    var body: some View {
        GeometryReader { g in
            let pull = max(0, g.frame(in: .scrollView).minY)
            background
                .frame(width: g.size.width, height: g.size.height + pull)
                .offset(y: -pull)
        }
    }
}

/// A number that counts up from zero when it first appears, then rolls on changes.
struct CountUpText: View {
    let value: Int
    var suffix = ""
    @State private var shown = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Text("\(shown)\(suffix)")
            .monospacedDigit()
            .contentTransition(.numericText(value: Double(shown)))
            .onAppear {
                if reduceMotion { shown = value; return }
                withAnimation(.spring(response: 0.9, dampingFraction: 0.9).delay(0.25)) { shown = value }
            }
            .onDisappear { shown = 0 }
            .onChange(of: value) { _, new in withAnimation(.snappy) { shown = new } }
    }
}

extension View {
    func enter(_ delay: Double = 0, y: CGFloat = 16) -> some View { modifier(Enter(delay: delay, y: y)) }
    func popIn(_ delay: Double = 0) -> some View { modifier(PopIn(delay: delay)) }
    func bob(_ amount: CGFloat = 8, period: Double = 2, delay: Double = 0) -> some View {
        modifier(Bob(amount: amount, period: period, delay: delay))
    }
    func scrollFade() -> some View { modifier(ScrollFade()) }
    func breathe(_ active: Bool, color: Color = .white) -> some View { modifier(Breathe(active: active, color: color)) }
}

/// Springs down a touch while pressed.
struct SpringPress: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.5), value: configuration.isPressed)
    }
}

/// A pulsing green "on air" dot.
struct LiveDot: View {
    var color: Color = W.live
    var size: CGFloat = 9
    @State private var pulse = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Circle().fill(color).frame(width: size, height: size)
            .background(
                Circle().stroke(color, lineWidth: 2)
                    .scaleEffect(pulse ? 2.4 : 1)
                    .opacity(pulse ? 0 : 0.7)
            )
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.easeOut(duration: 1.6).repeatForever(autoreverses: false)) { pulse = true }
            }
    }
}

/// Equaliser bars that dance while `active`.
struct DancingBars: View {
    var count = 24
    var active: Bool
    var color: Color
    var maxHeight: CGFloat = 44
    var barWidth: CGFloat = 4
    var spacing: CGFloat = 4

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: !active)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            HStack(alignment: .center, spacing: spacing) {
                ForEach(0..<count, id: \.self) { i in
                    let base = 0.25 + 0.75 * abs(sin(Double(i) * 1.3 + 0.6))
                    let wobble = active ? (0.55 + 0.45 * sin(t * (4 + Double(i % 5)) + Double(i))) : 0.22
                    Capsule().fill(color)
                        .frame(width: barWidth, height: max(4, maxHeight * base * wobble))
                }
            }
            .frame(height: maxHeight)
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Shared pieces

struct SectionLabel: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        Text(text)
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(W.muted)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct StepHeader: View {
    let step: Int
    var body: some View {
        HStack(spacing: 14) {
            HStack(spacing: 6) {
                ForEach(1...3, id: \.self) { i in
                    Capsule().fill(i <= step ? W.signal : W.line).frame(height: 6)
                }
            }
            .animation(.spring(response: 0.5, dampingFraction: 0.8), value: step)
            Text("\(step) of 3")
                .font(.system(size: 13, weight: .heavy, design: .rounded))
                .foregroundStyle(W.muted)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Step \(step) of 3")
    }
}

struct BigButton: View {
    let title: String
    var color: Color = W.signal
    var enabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(W.gloss, in: Capsule())
                .overlay(Capsule().stroke(.white.opacity(0.12), lineWidth: 1))
                .opacity(enabled ? 1 : 0.35)
                .shadow(color: .black.opacity(enabled ? 0.25 : 0), radius: 16, y: 10)
        }
        .buttonStyle(SpringPress())
        .disabled(!enabled)
    }
}

extension Font {
    /// SF Pro with Apple-style weights: titles bold, labels semibold, body medium.
    static func walkie(_ size: CGFloat, _ weight: Font.Weight = .heavy) -> Font {
        let w: Font.Weight
        switch weight {
        case .black: w = .bold
        case .heavy: w = .semibold
        case .bold: w = size >= 20 ? .bold : .medium
        default: w = weight
        }
        return .system(size: size, weight: w)
    }
}

/// The short "over" chirp a walkie-talkie makes when someone lets go of the button.
enum Beep {
    static func roger() {
        #if canImport(UIKit)
        AudioServicesPlaySystemSound(1113)
        #endif
    }
}

#if canImport(UIKit)
/// Opens the system contact picker. It runs in its own process, so Walkie sees only
/// the people you tap and needs no Contacts permission.
@MainActor
final class ContactPicker: NSObject, CNContactPickerDelegate {
    struct Picked { let name: String; let phone: String; let photo: Data? }

    private static var current: ContactPicker?
    private let onPick: ([Picked]) -> Void
    private let countryCode: String

    private init(countryCode: String, onPick: @escaping ([Picked]) -> Void) {
        self.countryCode = countryCode
        self.onPick = onPick
    }

    static func present(countryCode: String, onPick: @escaping ([Picked]) -> Void) {
        let picker = CNContactPickerViewController()
        picker.displayedPropertyKeys = [CNContactPhoneNumbersKey]
        picker.predicateForEnablingContact = NSPredicate(format: "phoneNumbers.@count > 0")
        let coordinator = ContactPicker(countryCode: countryCode, onPick: onPick)
        picker.delegate = coordinator
        current = coordinator
        topController()?.present(picker, animated: true)
    }

    private static func topController() -> UIViewController? {
        let window = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)
        var top = window?.rootViewController
        while let next = top?.presentedViewController { top = next }
        return top
    }

    nonisolated func contactPicker(_ picker: CNContactPickerViewController, didSelect contacts: [CNContact]) {
        MainActor.assumeIsolated {
            onPick(contacts.compactMap(picked))
            Self.current = nil
        }
    }

    nonisolated func contactPickerDidCancel(_ picker: CNContactPickerViewController) {
        MainActor.assumeIsolated { Self.current = nil }
    }

    private func picked(_ contact: CNContact) -> Picked? {
        guard let raw = contact.phoneNumbers.first?.value.stringValue else { return nil }
        let name = CNContactFormatter.string(from: contact, style: .fullName) ?? "New friend"
        let phone = raw.hasPrefix("+") ? raw : "\(countryCode) \(raw)"
        return Picked(name: name, phone: phone, photo: contact.thumbnailImageData)
    }
}
#endif
