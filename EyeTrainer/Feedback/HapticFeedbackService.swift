import UIKit

@MainActor
public final class HapticFeedbackService {
    private let lightImpact = UIImpactFeedbackGenerator(style: .light)
    private let mediumImpact = UIImpactFeedbackGenerator(style: .medium)
    private let rigidImpact = UIImpactFeedbackGenerator(style: .rigid)
    private let notification = UINotificationFeedbackGenerator()

    public init() {
        lightImpact.prepare()
        mediumImpact.prepare()
        notification.prepare()
    }

    public func play(event: FeedbackEvent) {
        switch event {
        case .calibrationComplete:
            notification.notificationOccurred(.success)
        case .countdownTick:
            lightImpact.impactOccurred(intensity: 0.55)
        case .guessingStarted:
            mediumImpact.impactOccurred(intensity: 0.95)
        case .stretchZoneEntered:
            lightImpact.impactOccurred(intensity: 0.70)
        case .headTurnWarning:
            rigidImpact.impactOccurred(intensity: 0.85)
        case .roundHit:
            notification.notificationOccurred(.success)
        case .roundMiss:
            mediumImpact.impactOccurred(intensity: 0.6)
        case .roundTimeout:
            notification.notificationOccurred(.error)
        }
    }
}
