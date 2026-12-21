import AVFoundation
import Foundation

/// Synthesizes soft, click-free zen harmonic chimes in memory using AVAudioEngine.
@MainActor
public final class ZenAudioSynthesizer {
    private let engine = AVAudioEngine()
    private let playerNode = AVAudioPlayerNode()
    private let format: AVAudioFormat
    private var isStarted = false

    public init() {
        let sampleRate = 44_100.0
        self.format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        engine.attach(playerNode)
        engine.connect(playerNode, to: engine.mainMixerNode, format: format)
        engine.mainMixerNode.outputVolume = 0.65
    }

    public func play(event: FeedbackEvent) {
        ensureEngineStarted()
        guard isStarted else { return }

        switch event {
        case .calibrationComplete:
            scheduleChord(frequencies: [523.25, 659.25], duration: 0.35, gain: 0.22)

        case .countdownTick(let secondsLeft):
            // Gentle ascending tick for 3 -> 2 -> 1
            let freq = secondsLeft == 1 ? 523.25 : (secondsLeft == 2 ? 440.0 : 392.0)
            scheduleTone(frequency: freq, duration: 0.14, gain: 0.14)

        case .guessingStarted:
            // Clear, warm chime signaling "Look left or right now!"
            scheduleChord(frequencies: [587.33, 880.0], duration: 0.40, gain: 0.24)

        case .stretchZoneEntered:
            // Gentle warm tone confirming neck/back stretch zone entry (helpful during head turns)
            scheduleChord(frequencies: [440.0, 659.25], duration: 0.24, gain: 0.16)

        case .headTurnWarning:
            scheduleTone(frequency: 220.0, duration: 0.18, gain: 0.18)

        case .roundHit:
            scheduleChord(frequencies: [523.25, 659.25, 783.99], duration: 0.65, gain: 0.24)

        case .roundMiss:
            scheduleChord(frequencies: [392.0, 440.0], duration: 0.42, gain: 0.16)

        case .roundTimeout:
            scheduleTone(frequency: 196.0, duration: 0.45, gain: 0.22)
        }
    }

    private func ensureEngineStarted() {
        guard !isStarted else { return }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
            try engine.start()
            playerNode.play()
            isStarted = true
        } catch {
            isStarted = false
        }
    }

    private func scheduleTone(frequency: Double, duration: Double, gain: Float) {
        scheduleChord(frequencies: [frequency], duration: duration, gain: gain)
    }

    private func scheduleChord(frequencies: [Double], duration: Double, gain: Float) {
        let sampleRate = format.sampleRate
        let frameCount = AVAudioFrameCount(max(1, Int(sampleRate * duration)))
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount),
              let channelData = buffer.floatChannelData?[0] else {
            return
        }
        buffer.frameLength = frameCount

        let attackSamples = max(1.0, sampleRate * 0.015)
        let totalSamples = Double(frameCount)
        let normFactor = 1.0 / Double(max(1, frequencies.count))

        for i in 0..<Int(frameCount) {
            let t = Double(i) / sampleRate
            let attack = min(1.0, Double(i) / attackSamples)
            let progress = Double(i) / totalSamples
            let decay = exp(-4.2 * progress) * (1.0 - pow(progress, 4.0))
            let envelope = attack * max(0.0, decay)

            var sample = 0.0
            for freq in frequencies {
                let fundamental = sin(2.0 * .pi * freq * t)
                let overtone = 0.22 * sin(2.0 * .pi * (freq * 2.0) * t) * exp(-6.0 * progress)
                sample += (fundamental + overtone) * normFactor
            }

            channelData[i] = Float(sample * envelope) * gain
        }

        playerNode.scheduleBuffer(buffer, completionHandler: nil)
    }
}
