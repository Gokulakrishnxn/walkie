import SwiftUI

struct ProfileView: View {
    @Environment(AppSession.self) private var session
    @Environment(VoiceStore.self) private var voice

    @State private var name = ""
    @State private var autoPlay = true
    @State private var confirmSignOut = false
    @State private var saved = false

    var body: some View {
        NavigationStack {
            List {
                if let me = session.me {
                    Section {
                        VStack(spacing: 12) {
                            AvatarView(name: me.name, color: me.color, size: 96, isLive: voice.isLive)
                            Text(me.name).font(W.title(26)).foregroundStyle(W.ink)
                            Text(me.phone).font(W.text(15)).foregroundStyle(W.muted)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .listRowBackground(Color.clear)
                    }

                    Section("Name") {
                        HStack {
                            TextField("Your name", text: $name).font(W.text(17)).nameInput()
                            if name.trimmingCharacters(in: .whitespaces) != me.name && !name.trimmingCharacters(in: .whitespaces).isEmpty {
                                Button("Save") {
                                    Task {
                                        try? await session.update(name: name)
                                        saved.toggle()
                                    }
                                }
                                .font(W.text(16, .bold)).foregroundStyle(W.signal)
                            }
                        }
                    }
                    .listRowBackground(W.card)

                    Section("Colour") {
                        HStack(spacing: 14) {
                            ForEach(W.avatarPalette, id: \.key) { option in
                                Circle()
                                    .fill(option.color)
                                    .frame(width: 34, height: 34)
                                    .overlay(Circle().strokeBorder(W.ink, lineWidth: me.color == option.key ? 3 : 0))
                                    .onTapGesture { Task { try? await session.update(color: option.key) } }
                                    .accessibilityLabel(option.key)
                                    .accessibilityAddTraits(me.color == option.key ? .isSelected : [])
                            }
                        }
                        .padding(.vertical, 6)
                    }
                    .listRowBackground(W.card)
                }

                Section {
                    Toggle(isOn: $autoPlay) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Auto-play incoming").font(W.text(17, .semibold))
                            Text("Hear messages hands-free while Walkie is open, like a real walkie-talkie.")
                                .font(W.text(13)).foregroundStyle(W.muted)
                        }
                    }
                    .tint(W.signal)
                    .onChange(of: autoPlay) { _, on in voice.autoPlay = on }
                }
                .listRowBackground(W.card)

                Section {
                    Button("Log out", role: .destructive) { confirmSignOut = true }
                        .font(W.text(17, .semibold))
                }
                .listRowBackground(W.card)
            }
            .scrollContentBackground(.hidden)
            .background(W.bg.ignoresSafeArea())
            .navigationTitle("Profile")
            .sensoryFeedback(.success, trigger: saved)
            .onAppear {
                name = session.me?.name ?? ""
                autoPlay = voice.autoPlay
            }
            .confirmationDialog("Log out of Walkie?", isPresented: $confirmSignOut, titleVisibility: .visible) {
                Button("Log out", role: .destructive) { Task { await session.signOut() } }
            }
        }
    }
}
