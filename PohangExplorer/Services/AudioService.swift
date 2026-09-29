import AVFoundation
import Observation

/// 녹음. 미터링 값을 모아 두었다가 비단에 파형으로 쓴다.
@MainActor
@Observable
final class AudioRecorder {
    private(set) var isRecording = false
    private(set) var elapsed: Double = 0
    private(set) var levels: [Float] = []
    /// 마지막으로 멈춘 녹음. 직접 멈췄든 최대 길이에 닿았든 여기로 모인다.
    private(set) var lastResult: (file: String, duration: Double, levels: [Float])?
    var errorMessage: String?

    private var recorder: AVAudioRecorder?
    private var timer: Timer?
    private var fileURL: URL?
    private var maxSeconds: Double = 10

    func start(maxSeconds: Double) async {
        errorMessage = nil
        guard await AVAudioApplication.requestRecordPermission() else {
            errorMessage = "설정에서 마이크 권한을 켜주세요."
            return
        }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
            try session.setActive(true)

            let url = MediaStore.newAudioURL()
            let settings: [String: Any] = [
                AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
                AVSampleRateKey: 44_100,
                AVNumberOfChannelsKey: 1,
                AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue,
            ]
            let recorder = try AVAudioRecorder(url: url, settings: settings)
            recorder.isMeteringEnabled = true
            recorder.record()

            self.recorder = recorder
            self.fileURL = url
            self.maxSeconds = maxSeconds
            levels = []
            elapsed = 0
            lastResult = nil
            isRecording = true
            timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
                Task { @MainActor in self?.tick() }
            }
        } catch {
            errorMessage = "녹음을 시작하지 못했어요."
        }
    }

    private func tick() {
        guard let recorder, isRecording else { return }
        recorder.updateMeters()
        let power = recorder.averagePower(forChannel: 0)
        levels.append(max(0, min(1, (power + 50) / 50)))
        elapsed = recorder.currentTime
        if elapsed >= maxSeconds { _ = stop() }
    }

    /// 녹음을 멈추고 (파일명, 길이, 파형 48칸)을 돌려준다.
    func stop() -> (file: String, duration: Double, levels: [Float])? {
        guard let recorder, let fileURL else { return nil }
        let duration = recorder.currentTime
        recorder.stop()
        timer?.invalidate()
        timer = nil
        isRecording = false
        self.recorder = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        guard duration > 0.3 else {
            try? FileManager.default.removeItem(at: fileURL)
            lastResult = nil
            return nil
        }
        let result = (file: fileURL.lastPathComponent, duration: duration, levels: Self.downsample(levels, to: 48))
        lastResult = result
        return result
    }

    func cancel() {
        guard let fileURL else { return }
        _ = stop()
        lastResult = nil
        try? FileManager.default.removeItem(at: fileURL)
    }

    static func downsample(_ values: [Float], to count: Int) -> [Float] {
        guard values.count > count else { return values }
        let chunk = Double(values.count) / Double(count)
        return (0..<count).map { index in
            let lower = Int(Double(index) * chunk)
            let upper = min(values.count, Int(Double(index + 1) * chunk))
            let slice = values[lower..<max(lower + 1, upper)]
            return slice.reduce(0, +) / Float(slice.count)
        }
    }
}

/// 말풍선 안 재생. 한 번에 하나만 재생한다.
@MainActor
@Observable
final class AudioPlayer: NSObject, AVAudioPlayerDelegate {
    static let shared = AudioPlayer()

    private(set) var playingFile: String?
    private var player: AVAudioPlayer?

    func toggle(_ file: String) {
        if playingFile == file {
            stop()
            return
        }
        stop()
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback)
            try AVAudioSession.sharedInstance().setActive(true)
            let player = try AVAudioPlayer(contentsOf: MediaStore.url(file))
            player.delegate = self
            player.play()
            self.player = player
            playingFile = file
        } catch {
            playingFile = nil
        }
    }

    func stop() {
        player?.stop()
        player = nil
        playingFile = nil
    }

    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor in self.stop() }
    }
}
