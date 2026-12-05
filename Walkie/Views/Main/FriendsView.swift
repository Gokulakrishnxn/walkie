import SwiftUI

/// Invite by link, add by phone number or invite code, and manage friends.
struct FriendsView: View {
    @Environment(AppSession.self) private var session
    @Environment(FriendsStore.self) private var friends

    @State private var showAddByNumber = false
    @State private var code = ""
    @State private var isJoining = false
    @State private var message: String?
    @State private var pendingRemoval: Profile?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    inviteCard
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }

                Section {
                    Button { showAddByNumber = true } label: {
                        Label("Add by phone number", systemImage: "phone.badge.plus")
                            .font(W.text(17, .semibold)).foregroundStyle(W.ink)
                    }
                    HStack(spacing: 10) {
                        Image(systemName: "ticket").foregroundStyle(W.ink)
                        TextField("Have an invite code?", text: $code)
                            .font(W.text(17)).codeInput()
                            .onSubmit(join)
                        if isJoining {
                            ProgressView()
                        } else if !code.isEmpty {
                            Button("Join", action: join).font(W.text(16, .bold)).foregroundStyle(W.signal)
                        }
                    }
                } footer: {
                    if let message { Text(message).font(W.text(14)) }
                }
                .listRowBackground(W.card)

                Section("Friends · \(friends.friends.count)") {
                    if friends.friends.isEmpty {
                        Text("No friends yet. Share your link to get started.")
                            .font(W.text(15)).foregroundStyle(W.muted)
                    }
                    ForEach(friends.friends) { friend in
                        NavigationLink(value: friend) {
                            HStack(spacing: 14) {
                                AvatarView(name: friend.name, color: friend.color, size: 44)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(friend.name).font(W.text(17, .bold)).foregroundStyle(W.ink)
                                    Text(friend.phone).font(W.text(14)).foregroundStyle(W.muted)
                                }
                            }
                        }
                        .swipeActions {
                            Button("Remove", role: .destructive) { pendingRemoval = friend }
                        }
                    }
                }
                .listRowBackground(W.card)
            }
            .scrollContentBackground(.hidden)
            .background(W.bg.ignoresSafeArea())
            .navigationTitle("Friends")
            .navigationDestination(for: Profile.self) { TalkView(friend: $0) }
            .refreshable { await friends.load() }
            .task { await friends.ensureInviteCode() }
            .sheet(isPresented: $showAddByNumber) { AddByNumberSheet() }
            .confirmationDialog(
                "Remove \(pendingRemoval?.name ?? "")?",
                isPresented: .constant(pendingRemoval != nil),
                titleVisibility: .visible
            ) {
                Button("Remove friend", role: .destructive) {
                    guard let friend = pendingRemoval else { return }
                    pendingRemoval = nil
                    Task { try? await friends.remove(friend) }
                }
                Button("Cancel", role: .cancel) { pendingRemoval = nil }
            } message: {
                Text("You'll both stop hearing each other. You can add them again later.")
            }
        }
    }

    private var inviteCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Image(systemName: "link").font(.system(size: 18, weight: .bold))
                Text("Invite with a link").font(W.text(19, .heavy))
            }
            .foregroundStyle(.white)
            Text("Anyone who opens your link joins your channels instantly.")
                .font(W.text(15)).foregroundStyle(.white.opacity(0.85))

            if let code = friends.inviteCode, let me = session.me {
                HStack {
                    Text(code).font(W.mono(22)).foregroundStyle(.white).kerning(3)
                    Spacer()
                    ShareLink(item: friends.inviteMessage(code: code, me: me)) {
                        Label("Share", systemImage: "square.and.arrow.up")
                            .font(W.text(16, .bold))
                            .foregroundStyle(W.signal)
                            .padding(.horizontal, 16).padding(.vertical, 10)
                            .background(.white, in: Capsule())
                    }
                }
            } else {
                ProgressView().tint(.white)
            }
        }
        .padding(20)
        .background(W.signal.gradient, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
    }

    private func join() {
        let trimmed = code.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty, !isJoining else { return }
        isJoining = true
        message = nil
        Task {
            defer { isJoining = false }
            do {
                let friend = try await friends.accept(code: trimmed)
                message = "Connected with \(friend.name) 🎉"
                code = ""
            } catch {
                message = error.friendly
            }
        }
    }
}

private struct AddByNumberSheet: View {
    @Environment(FriendsStore.self) private var friends
    @Environment(\.dismiss) private var dismiss

    @State private var form = OnboardingForm()
    @State private var showCountries = false
    @State private var isAdding = false
    @State private var error: String?
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            StepScaffold(
                title: "Add by number",
                subtitle: "If they're on Walkie, you'll be connected right away.",
                error: error
            ) {
                PhoneField(form: form, focused: $focused) { showCountries = true }
            } footer: {
                LoadingButton(title: "Add friend", isLoading: isAdding, action: add)
                    .disabled(!form.isPhoneValid)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } }
            }
            .sheet(isPresented: $showCountries) { CountryPicker(selection: $form.country) }
            .onAppear { focused = true }
        }
        .presentationDetents([.medium, .large])
    }

    private func add() {
        isAdding = true
        error = nil
        Task {
            defer { isAdding = false }
            do {
                try await friends.add(phone: form.phone)
                dismiss()
            } catch {
                self.error = error.friendly
            }
        }
    }
}
