import AVFoundation
import Foundation
import Observation

/// Records push-to-talk clips and plays incoming ones, one at a time.
@MainActor @Observable
final class AudioEngine: NSObject {
    static let maxClipLength: TimeInterval = 60

    private(set) var isRecording = false
    private(set) var recordingStarted: Date?
    private(set) var level: Double = 0          // 0…1, for the live meter
    private(set) var playingId: UUID?
    private(set) var playProgress: Double = 0

    private var recorder: AVAudioRecorder?
    private var player: AVAudioPlayer?
    private var meterTimer: Timer?
    private var onFinish: (() -> Void)?

    // MARK: Permission

    func requestMicrophone() async -> Bool {
        #if os(iOS)
        return await AVAudioApplication.requestRecordPermission()
        #else
        return true
        #endif
    }

    private func activateSession() throws {
        #if os(iOS)
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playAndRecord, mode: .spokenAudio,
                                options: [.defaultToSpeaker, .allowBluetoothA2DP, .duckOthers])
        try session.setActive(true)
        #endif
    }

    // MARK: Recording

    func startRecording() throws {
        stopPlayback()
        try activateSession()
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString.lowercased())
            .appendingPathExtension("m4a")
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 22_050,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.medium.rawValue,
        ]
        let recorder = try AVAudioRecorder(url: url, settings: settings)
        recorder.isMeteringEnabled = true
        recorder.record(forDuration: Self.maxClipLength)
        self.recorder = recorder
        isRecording = true
        recordingStarted = .now
        startMeter()
    }

    /// Stops recording. Returns the clip, or nil if it was too short to send.
    func stopRecording() -> (url: URL, duration: TimeInterval)? {
        guard let recorder else { return nil }
        let duration = recorder.currentTime
        recorder.stop()
        self.recorder = nil
        isRecording = false
        recordingStarted = nil
        stopMeter()
        guard duration >= 0.4 else {
            try? FileManager.default.removeItem(at: recorder.url)
            return nil
        }
        return (recorder.url, duration)
    }

    func cancelRecording() {
        if let clip = stopRecording() { try? FileManager.default.removeItem(at: clip.url) }
    }

    // MARK: Playback

    func play(_ data: Data, id: UUID, onFinish: (() -> Void)? = nil) throws {
        stopPlayback()
        try activateSession()
        let player = try AVAudioPlayer(data: data)
        player.delegate = self
        player.play()
        self.player = player
        self.onFinish = onFinish
        playingId = id
        playProgress = 0
        startMeter()
    }

    func stopPlayback() {
        player?.stop()
        player = nil
        playingId = nil
        playProgress = 0
        if !isRecording { stopMeter() }
    }

    private func finishedPlaying() {
        let callback = onFinish
        onFinish = nil
        stopPlayback()
        callback?()
    }

    // MARK: Meter

    private func startMeter() {
        meterTimer?.invalidate()
        meterTimer = Timer.scheduledTimer(withTimeInterval: 1 / 20, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
    }

    private func stopMeter() {
        meterTimer?.invalidate()
        meterTimer = nil
        level = 0
    }

    private func tick() {
        if let recorder, recorder.isRecording {
            recorder.updateMeters()
            let db = Double(recorder.averagePower(forChannel: 0)) // -160…0
            level = max(0, min(1, (db + 50) / 50))
        } else if isRecording {
            // Hit the max length: stop the meter; the UI's release will collect the clip.
            level = 0
        }
        if let player, player.duration > 0 {
            playProgress = player.currentTime / player.duration
        }
    }
}

extension AudioEngine: AVAudioPlayerDelegate {
    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor in self.finishedPlaying() }
    }
}
