import SwiftUI
import PhotosUI

// MARK: - Profile + settings

/// One screen for who you are and how Walkie behaves: an aurora identity card,
/// then grouped settings in the style of iOS Settings, on the app's black canvas.
struct ProfileScreen: View {
    @Environment(DemoStore.self) private var store
    @State private var editing = false
    @State private var confirmDelete = false

    private let card = Color(hex: 0x1C1C1E)
    private let soft = Color.white.opacity(0.55)
    private var inviteURL: URL { URL(string: "https://" + store.inviteLink)! }

    var body: some View {
        @Bindable var store = store
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                header
                settings.padding(.horizontal, 16)
            }
            .padding(.bottom, 28)
        }
        .ignoresSafeArea(edges: .top)
        .background(W.night.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .toolbarBackground(W.night, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
        .toolbarColorScheme(.dark, for: .tabBar)
        .sheet(isPresented: $editing) { EditProfileSheet() }
        .confirmationDialog("Delete your account?", isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("Delete account", role: .destructive) { store.signOut() }
        } message: {
            Text("Your profile, friends and clips will be removed. This can't be undone.")
        }
    }

    private var settings: some View {
        @Bindable var store = store
        return VStack(spacing: 0) {
                inviteCard.padding(.top, 16).enter(0.12)

                group("Talking", delay: 0.16) {
                    toggleRow("Auto-play new clips", "play.fill", W.mint, $store.autoPlay)
                    divider
                    toggleRow("Roger beep", "dot.radiowaves.right", W.lavender, $store.rogerBeep)
                    divider
                    menuRow("Audio output", "speaker.wave.2.fill", W.blush,
                            value: ["Speaker", "Earpiece", "Bluetooth"][store.output]) {
                        Picker("Audio output", selection: $store.output) {
                            Text("Speaker").tag(0); Text("Earpiece").tag(1); Text("Bluetooth").tag(2)
                        }
                    }
                    divider
                    volumeRow
                }

                group("Notifications", delay: 0.2) {
                    toggleRow("Notifications", "bell.fill", Color(hex: 0xFF9F7A), $store.notifications)
                    divider
                    toggleRow("Do not disturb", "moon.fill", W.lavender, $store.doNotDisturb)
                }

                group("Privacy", delay: 0.24) {
                    linkRow("Who can add me", "person.badge.plus", W.mint, value: "Everyone")
                    divider
                    linkRow("Blocked people", "hand.raised.fill", W.blush, value: "None")
                    divider
                    linkRow("Keep clips", "clock.arrow.circlepath", W.lime, value: "30 days")
                }

                group("Appearance", delay: 0.28) { themePicker }

                group("Support", delay: 0.32) {
                    linkRow("Help centre", "questionmark", Color(hex: 0x8E8E93))
                    divider
                    linkRow("Privacy policy", "lock.fill", Color(hex: 0x8E8E93))
                    divider
                    linkRow("Terms", "doc.text.fill", Color(hex: 0x8E8E93))
                }

                VStack(spacing: 0) {
                    Button { store.signOut() } label: {
                        Text("Sign out").font(.walkie(17, .medium)).foregroundStyle(.white)
                            .frame(maxWidth: .infinity, minHeight: 52)
                    }
                    Rectangle().fill(.white.opacity(0.08)).frame(height: 1)
                    Button { confirmDelete = true } label: {
                        Text("Delete account").font(.walkie(17, .medium)).foregroundStyle(W.danger)
                            .frame(maxWidth: .infinity, minHeight: 52)
                    }
                }
                .background(card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                .buttonStyle(SpringPress())
                .padding(.top, 28)
                .enter(0.36)

                Text("Walkie 1.0 (1)").font(.walkie(12, .medium)).foregroundStyle(soft).padding(.top, 14)
        }
    }

    // MARK: Identity

    /// Home-style hero: full-bleed aurora with rounded bottom, white type on top.
    private var header: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                Menu {
                    Picker("Status", selection: Bindable(store).status) {
                        ForEach(DemoStore.Status.allCases, id: \.self) { s in Text(s.label).tag(s) }
                    }
                } label: {
                    HStack(spacing: 7) {
                        LiveDot(color: store.status.color, size: 8)
                        Text(store.status.label).font(.system(size: 15, weight: .medium)).contentTransition(.opacity)
                        Image(systemName: "chevron.down").font(.system(size: 11, weight: .semibold)).opacity(0.8)
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14).frame(height: 40)
                    .background(.white.opacity(0.22), in: Capsule())
                }
                .accessibilityLabel("Status: \(store.status.label)")
                Spacer()
                ShareLink(item: inviteURL) {
                    Image(systemName: "qrcode").font(.system(size: 16, weight: .medium)).foregroundStyle(.white)
                        .frame(width: 40, height: 40).background(.white.opacity(0.22), in: Circle())
                }
                .accessibilityLabel("Share my profile")
                Button { editing = true } label: {
                    Image(systemName: "pencil").font(.system(size: 16, weight: .medium)).foregroundStyle(.white)
                        .frame(width: 40, height: 40).background(.white.opacity(0.22), in: Circle())
                }
                .buttonStyle(SpringPress())
                .accessibilityLabel("Edit profile")
            }
            .enter()

            Button { editing = true } label: {
                MyAvatar(size: 96)
                    .padding(3)
                    .overlay(Circle().stroke(.white, lineWidth: 3))
                    .overlay(alignment: .bottomTrailing) {
                        Circle().fill(store.status.color).frame(width: 22, height: 22)
                            .overlay(Circle().stroke(.white, lineWidth: 3))
                            .offset(x: -4, y: -4)
                    }
                    .shadow(color: .black.opacity(0.12), radius: 14, y: 8)
            }
            .buttonStyle(SpringPress())
            .accessibilityLabel("Edit photo")
            .padding(.top, 30)
            .popIn(0.08)

            Text(store.name)
                .font(.system(size: 38, weight: .bold)).tracking(-1.4)
                .foregroundStyle(.white)
                .lineLimit(1).minimumScaleFactor(0.7)
                .shadow(color: .black.opacity(0.08), radius: 8, y: 2)
                .padding(.top, 18)
                .enter(0.12)
            Text("\(store.countryCode) \(store.phone)")
                .font(.system(size: 16, weight: .medium)).foregroundStyle(.white.opacity(0.8))
                .padding(.top, 2)
                .enter(0.14)

            HStack(spacing: 10) {
                stat(store.friends.count, "Friends")
                stat(store.clips.filter(\.mine).count + 123, "Clips sent")
                stat(42, "Talk time", suffix: "m")
            }
            .padding(.top, 24)
            .enter(0.18)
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

    private func stat(_ value: Int, _ label: String, suffix: String = "") -> some View {
        VStack(alignment: .leading, spacing: 2) {
            CountUpText(value: value, suffix: suffix).font(.system(size: 22, weight: .bold))
            Text(label).font(.system(size: 13, weight: .medium)).opacity(0.85)
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14).padding(.vertical, 12)
        .background(.white.opacity(0.2), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(.white.opacity(0.3), lineWidth: 1))
    }

    private var inviteCard: some View {
        HStack(spacing: 12) {
            Image(systemName: "link").font(.system(size: 16, weight: .semibold)).foregroundStyle(Color(hex: 0x0B0B0F))
                .frame(width: 40, height: 40).background(W.lime, in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text("Invite your people").font(.walkie(15, .bold)).foregroundStyle(.white)
                Text(store.inviteLink).font(.walkie(13, .medium)).foregroundStyle(soft)
            }
            Spacer()
            ShareLink(item: inviteURL) {
                Text("Share").font(.walkie(14, .bold)).foregroundStyle(Color(hex: 0x0B0B0F))
                    .padding(.horizontal, 16).frame(height: 36)
                    .background(.white, in: Capsule())
            }
            .buttonStyle(SpringPress())
        }
        .padding(12)
        .background(card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    // MARK: Settings rows

    private func group<Content: View>(_ title: String, delay: Double, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.walkie(14, .medium)).foregroundStyle(soft).padding(.leading, 14)
            VStack(spacing: 0) { content() }
                .background(card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .padding(.top, 26)
        .enter(delay)
        .scrollFade()
    }

    private var divider: some View {
        Rectangle().fill(.white.opacity(0.08)).frame(height: 1).padding(.leading, 60)
    }

    private func icon(_ symbol: String, _ tint: Color) -> some View {
        Image(systemName: symbol).font(.system(size: 14, weight: .semibold)).foregroundStyle(Color(hex: 0x0B0B0F))
            .frame(width: 32, height: 32)
            .background(tint, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
    }

    private func toggleRow(_ label: String, _ symbol: String, _ tint: Color, _ isOn: Binding<Bool>) -> some View {
        HStack(spacing: 14) {
            icon(symbol, tint)
            Toggle(label, isOn: isOn.animation(.snappy))
                .font(.walkie(16, .medium)).foregroundStyle(.white)
                .tint(W.live)
        }
        .padding(.horizontal, 14).frame(minHeight: 56)
    }

    private func linkRow(_ label: String, _ symbol: String, _ tint: Color, value: String? = nil) -> some View {
        Button {} label: {
            HStack(spacing: 14) {
                icon(symbol, tint)
                Text(label).font(.walkie(16, .medium)).foregroundStyle(.white)
                Spacer()
                if let value { Text(value).font(.walkie(15, .regular)).foregroundStyle(soft) }
                Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(.white.opacity(0.3))
            }
            .padding(.horizontal, 14).frame(minHeight: 56)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func menuRow<M: View>(_ label: String, _ symbol: String, _ tint: Color, value: String, @ViewBuilder menu: () -> M) -> some View {
        HStack(spacing: 14) {
            icon(symbol, tint)
            Text(label).font(.walkie(16, .medium)).foregroundStyle(.white)
            Spacer()
            Menu { menu() } label: {
                HStack(spacing: 4) {
                    Text(value).font(.walkie(15, .regular)).contentTransition(.opacity)
                    Image(systemName: "chevron.up.chevron.down").font(.system(size: 11, weight: .semibold))
                }
                .foregroundStyle(soft)
            }
        }
        .padding(.horizontal, 14).frame(minHeight: 56)
    }

    private var volumeRow: some View {
        @Bindable var store = store
        return HStack(spacing: 14) {
            icon("speaker.fill", W.lime)
            Image(systemName: "speaker.fill").font(.system(size: 12)).foregroundStyle(soft)
            Slider(value: $store.volume).tint(.white).accessibilityLabel("Playback volume")
            Image(systemName: "speaker.wave.3.fill").font(.system(size: 12)).foregroundStyle(soft)
        }
        .padding(.horizontal, 14).frame(minHeight: 56)
    }

    private var themePicker: some View {
        HStack(spacing: 10) {
            ForEach(Array(["Light", "Dark", "Auto"].enumerated()), id: \.offset) { i, label in
                let on = store.theme == i
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) { store.theme = i }
                } label: {
                    VStack(spacing: 10) {
                        ThemeSwatch(kind: i)
                            .frame(height: 74)
                            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(on ? W.lime : .white.opacity(0.12), lineWidth: on ? 2.5 : 1))
                        HStack(spacing: 6) {
                            Image(systemName: on ? "checkmark.circle.fill" : "circle")
                                .font(.system(size: 15)).foregroundStyle(on ? W.lime : soft)
                                .contentTransition(.symbolEffect(.replace))
                            Text(label).font(.walkie(14, .medium)).foregroundStyle(.white)
                        }
                    }
                }
                .buttonStyle(SpringPress())
                .accessibilityLabel("\(label) appearance")
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .padding(14)
    }
}

/// A tiny phone screen previewing the light, dark or automatic appearance.
private struct ThemeSwatch: View {
    let kind: Int

    var body: some View {
        let light = Color(hex: 0xF2F2F7), dark = Color(hex: 0x2C2C2E)
        ZStack {
            switch kind {
            case 0: light
            case 1: dark
            default: HStack(spacing: 0) { light; dark }
            }
            VStack(alignment: .leading, spacing: 5) {
                Capsule().fill(W.aurora).frame(height: 14)
                Capsule().fill(.gray.opacity(0.5)).frame(width: 34, height: 5)
                Capsule().fill(.gray.opacity(0.35)).frame(width: 24, height: 5)
            }
            .padding(10)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

// MARK: - Edit profile

struct EditProfileSheet: View {
    @Environment(DemoStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var pick: PhotosPickerItem?

    var body: some View {
        @Bindable var store = store
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    ZStack(alignment: .bottomTrailing) {
                        MyAvatar(size: 120).shadow(color: .black.opacity(0.15), radius: 16, y: 10)
                        PhotosPicker(selection: $pick, matching: .images) {
                            Image(systemName: "camera.fill").font(.system(size: 15, weight: .semibold)).foregroundStyle(.white)
                                .frame(width: 40, height: 40).background(W.signal, in: Circle())
                                .overlay(Circle().stroke(W.bg, lineWidth: 3))
                        }
                        .accessibilityLabel("Upload a photo")
                    }
                    .popIn(0.05)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Name").font(.walkie(14, .medium)).foregroundStyle(W.muted)
                        TextField("Your name", text: $store.name)
                            .font(.walkie(17, .medium))
                            .padding(.horizontal, 16).frame(height: 52)
                            .background(W.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Avatar").font(.walkie(14, .medium)).foregroundStyle(W.muted)
                        AvatarPickerRow(pick: $pick, size: 38)
                            .padding(12)
                            .background(W.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Phone").font(.walkie(14, .medium)).foregroundStyle(W.muted)
                        HStack {
                            Text("\(store.countryCode) \(store.phone)").font(.walkie(17, .medium)).foregroundStyle(W.ink)
                            Spacer()
                            Image(systemName: "lock.fill").foregroundStyle(W.muted)
                        }
                        .padding(.horizontal, 16).frame(height: 52)
                        .background(W.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        Text("Only friends who have your number can find you.").font(.walkie(13, .regular)).foregroundStyle(W.muted)
                    }
                }
                .padding(20)
            }
            .background(W.bg.ignoresSafeArea())
            .navigationTitle("Edit profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }.fontWeight(.semibold).tint(W.signal)
                }
            }
        }
        .presentationDetents([.large])
        .presentationCornerRadius(32)
        .onChange(of: pick) { _, item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self) {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) { store.photo = data }
                }
            }
        }
    }
}
