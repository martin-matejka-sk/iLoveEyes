import Foundation

@MainActor
public final class FeedbackController: FeedbackProviding {
    private let audio: ZenAudioSynthesizer
    private let haptics: HapticFeedbackService
    private var settings: GameSettings

    public init(
        settings: GameSettings = GameSettings(),
        audio: ZenAudioSynthesizer = ZenAudioSynthesizer(),
        haptics: HapticFeedbackService = HapticFeedbackService()
    ) {
        self.settings = settings
        self.audio = audio
        self.haptics = haptics
    }

    public func updateSettings(_ settings: GameSettings) {
        self.settings = settings
    }

    public func trigger(_ event: FeedbackEvent) {
        if settings.soundEnabled {
            audio.play(event: event)
        }
        if settings.hapticsEnabled {
            haptics.play(event: event)
        }
    }
}
