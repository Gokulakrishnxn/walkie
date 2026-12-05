import SwiftUI

/// One-to-one channel: hold the big button to talk, release to send.
struct TalkView: View {
    let friend: Profile

    @Environment(AppSession.self) private var session
    @Environment(VoiceStore.self) private var voice
    @State private var isPressing = false
    @State private var error: String?
    @State private var sentTick = 0
    @State private var micDenied = false

    private var audio: AudioEngine { voice.audio }
    private var thread: [VoiceMessage] { voice.thread(with: friend.id) }

    var body: some View {
        VStack(spacing: 0) {
            header
            history
            talkPanel
        }
        .background(W.bg.ignoresSafeArea())
        .navigationTitle(friend.name)
        .inlineNavTitle()
        .task { await voice.loadThread(with: friend.id) }
        .onAppear { voice.focusedFriend = friend.id }
        .onDisappear {
            voice.focusedFriend = nil
            if audio.isRecording { audio.cancelRecording() }
        }
        .sensoryFeedback(.impact(weight: .heavy), trigger: isPressing)
        .sensoryFeedback(.success, trigger: sentTick)
        .alert("Microphone is off", isPresented: $micDenied) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Allow microphone access for Walkie in Settings to talk.")
        }
    }

    // MARK: Header

    private var header: some View {
        VStack(spacing: 8) {
            AvatarView(name: friend.name, color: friend.color, size: 72)
            Text(friend.phone).font(W.text(14)).foregroundStyle(W.muted)
        }
        .padding(.vertical, 12)
    }

    // MARK: History

    private var history: some View {
        ScrollView {
            LazyVStack(spacing: 10) {
                if thread.isEmpty {
                    Text("No messages yet.\nHold the button and say hi 👋")
                        .font(W.text(16)).foregroundStyle(W.muted)
                        .multilineTextAlignment(.center)
                        .padding(.top, 40)
                }
                ForEach(thread) { message in
                    ClipBubble(message: message, isMine: message.senderId == session.me?.id)
                        .rotationEffect(.degrees(180))
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        // Flipped so the newest clip sits at the bottom, next to the button.
        .rotationEffect(.degrees(180))
        .scrollIndicators(.hidden)
    }

    // MARK: Push-to-talk

    private var talkPanel: some View {
        VStack(spacing: 14) {
            Group {
                if let error {
                    Text(error).foregroundStyle(W.danger)
                } else if audio.isRecording, let started = audio.recordingStarted {
                    TimelineView(.periodic(from: started, by: 0.1)) { context in
                        Text("Talking · \(context.date.timeIntervalSince(started).clipLength)")
                            .foregroundStyle(W.signal)
                    }
                } else if voice.isSending {
                    Text("Sending…").foregroundStyle(W.muted)
                } else if audio.playingId != nil {
                    Text("Listening…").foregroundStyle(W.live)
                } else {
                    Text("Hold to talk").foregroundStyle(W.muted)
                }
            }
            .font(W.text(16, .bold))
            .frame(height: 22)

            PushToTalkButton(isPressing: isPressing, level: audio.level, isRecording: audio.isRecording)
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { _ in if !isPressing { pressBegan() } }
                        .onEnded { _ in pressEnded() }
                )
                .accessibilityLabel("Push to talk")
                .accessibilityHint("Hold to record a message for \(friend.name), release to send")
        }
        .padding(.top, 12)
        .padding(.bottom, 24)
        .frame(maxWidth: .infinity)
        .background(
            W.card
                .clipShape(UnevenRoundedRectangle(topLeadingRadius: 32, topTrailingRadius: 32))
                .ignoresSafeArea(edges: .bottom)
        )
    }

    private func pressBegan() {
        isPressing = true
        error = nil
        Task {
            guard await audio.requestMicrophone() else {
                isPressing = false
                micDenied = true
                return
            }
            // The finger may already be up by the time permission resolves.
            guard isPressing else { return }
            do { try audio.startRecording() } catch { self.error = "Couldn't start the mic." }
        }
    }

    private func pressEnded() {
        isPressing = false
        guard let clip = audio.stopRecording() else { return }
        Task {
            do {
                try await voice.send(clip: clip.url, duration: clip.duration, to: friend.id)
                sentTick += 1
            } catch {
                self.error = error.friendly
            }
        }
    }
}

struct PushToTalkButton: View {
    var isPressing: Bool
    var level: Double
    var isRecording: Bool

    var body: some View {
        ZStack {
            Circle()
                .fill(W.signal.opacity(0.14))
                .frame(width: 210, height: 210)
                .scaleEffect(isRecording ? 1 + level * 0.25 : 0.9)
                .animation(.easeOut(duration: 0.12), value: level)
            Circle()
                .fill(W.signal.opacity(0.22))
                .frame(width: 176, height: 176)
                .scaleEffect(isRecording ? 1 + level * 0.12 : 0.95)
                .animation(.easeOut(duration: 0.12), value: level)
            Circle()
                .fill(W.signal.gradient)
                .frame(width: 148, height: 148)
                .shadow(color: W.signal.opacity(0.5), radius: isPressing ? 10 : 22, y: isPressing ? 4 : 12)
                .overlay(
                    Image(systemName: isRecording ? "waveform" : "mic.fill")
                        .font(.system(size: 50, weight: .bold))
                        .foregroundStyle(.white)
                        .contentTransition(.symbolEffect(.replace))
                )
                .scaleEffect(isPressing ? 0.93 : 1)
                .animation(.spring(duration: 0.25), value: isPressing)
        }
        .frame(width: 220, height: 220)
        .contentShape(Circle())
    }
}

private struct ClipBubble: View {
    let message: VoiceMessage
    let isMine: Bool
    @Environment(VoiceStore.self) private var voice

    var body: some View {
        let isPlaying = voice.audio.playingId == message.id
        let unplayed = !isMine && message.playedAt == nil

        HStack {
            if isMine { Spacer(minLength: 60) }
            Button {
                Task { await voice.play(message) }
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: isPlaying ? "stop.fill" : "play.fill")
                        .font(.system(size: 15, weight: .heavy))
                        .foregroundStyle(isMine ? W.signal : .white)
                        .frame(width: 36, height: 36)
                        .background(isMine ? Color.white : W.signal, in: Circle())
                    WaveBars(seed: message.id.uuidString, count: 18,
                             color: isMine ? .white : W.ink,
                             progress: isPlaying ? voice.audio.playProgress : 1)
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(message.duration.clipLength).font(W.mono(13))
                        Text(message.date.walkieShort).font(W.text(11))
                            .opacity(0.7)
                    }
                    .foregroundStyle(isMine ? .white : W.ink)
                }
                .padding(.leading, 8).padding(.trailing, 14).padding(.vertical, 8)
                .background(isMine ? W.signal : W.card, in: Capsule())
                .overlay(Capsule().strokeBorder(unplayed ? W.signal : .clear, lineWidth: 2))
            }
            .buttonStyle(.plain)
            if !isMine { Spacer(minLength: 60) }
        }
    }
}
