import SwiftUI

@main
struct WalkieApp: App {
    @State private var session = AppSession()
    @State private var friends = FriendsStore()
    @State private var voice = VoiceStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(session)
                .environment(friends)
                .environment(voice)
                .task { await session.start() }
                .onOpenURL { session.handle($0) }
        }
    }
}

struct RootView: View {
    @Environment(AppSession.self) private var session
    @Environment(FriendsStore.self) private var friends
    @Environment(VoiceStore.self) private var voice

    @State private var inviteResult: String?

    var body: some View {
        Group {
            if !Backend.isConfigured {
                // No Supabase keys yet: run the full design on sample data.
                DemoRoot()
            } else {
                switch session.phase {
                case .loading:      LoadingView()
                case .signedOut:    OnboardingFlow()
                case .needsProfile: FinishProfileView()
                case .ready:        MainTabView()
                }
            }
        }
        .animation(.easeInOut(duration: 0.25), value: session.phase)
        .task(id: session.me?.id) {
            guard let me = session.me else {
                await voice.stop()
                friends.reset()
                return
            }
            await friends.load()
            await voice.start(me: me.id)
            await acceptPendingInvite()
        }
        .onChange(of: session.pendingInvite) { _, _ in
            Task { await acceptPendingInvite() }
        }
        .alert("Invite", isPresented: .constant(inviteResult != nil)) {
            Button("OK") { inviteResult = nil }
        } message: {
            Text(inviteResult ?? "")
        }
    }

    private func acceptPendingInvite() async {
        guard session.phase == .ready, let code = session.pendingInvite else { return }
        session.pendingInvite = nil
        do {
            let friend = try await friends.accept(code: code)
            inviteResult = "You and \(friend.name) are connected. Say hi! 📻"
        } catch {
            inviteResult = error.friendly
        }
    }
}

private struct LoadingView: View {
    @Environment(AppSession.self) private var session

    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: "antenna.radiowaves.left.and.right")
                .font(.system(size: 44, weight: .bold))
                .foregroundStyle(W.signal)
                .symbolEffect(.pulse)
            if let error = session.loadError {
                Text(error).font(W.text(16)).foregroundStyle(W.muted).multilineTextAlignment(.center)
                Button("Try again") { Task { await session.loadProfile() } }
                    .buttonStyle(PrimaryButtonStyle())
                    .frame(maxWidth: 220)
            }
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(W.bg.ignoresSafeArea())
    }
}

/// Signed in, but no profile row yet (e.g. sign-up was interrupted before the name was saved).
private struct FinishProfileView: View {
    @Environment(AppSession.self) private var session
    @State private var name = ""
    @State private var isSaving = false
    @State private var error: String?

    var body: some View {
        StepScaffold(title: "One last thing", subtitle: "What should friends call you?", error: error) {
            FieldBox {
                TextField("Your name", text: $name).font(W.text(20, .semibold)).nameInput()
            }
        } footer: {
            VStack(spacing: 10) {
                LoadingButton(title: "Continue", isLoading: isSaving) {
                    isSaving = true
                    Task {
                        defer { isSaving = false }
                        do { try await session.createProfile(name: name) } catch { self.error = error.friendly }
                    }
                }
                .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                Button("Use a different number") { Task { await session.signOut() } }
                    .font(W.text(15, .semibold)).foregroundStyle(W.muted)
            }
        }
    }
}

private struct SetupNeededView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Connect Supabase").font(W.title(28)).foregroundStyle(W.ink)
            Text("Copy Config/Secrets.example.xcconfig to Config/Secrets.xcconfig, fill in SUPABASE_HOST and SUPABASE_ANON_KEY, then rebuild. See README.md.")
                .font(W.text(16)).foregroundStyle(W.muted)
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(W.bg.ignoresSafeArea())
    }
}
