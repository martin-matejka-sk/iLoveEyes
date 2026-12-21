import Foundation

public enum FeedbackEvent: Sendable, Equatable {
    case calibrationComplete
    case countdownTick(secondsLeft: Int)
    case guessingStarted
    case stretchZoneEntered
    case headTurnWarning
    case roundHit
    case roundMiss
    case roundTimeout
}

@MainActor
public protocol FeedbackProviding: AnyObject {
    func updateSettings(_ settings: GameSettings)
    func trigger(_ event: FeedbackEvent)
}
