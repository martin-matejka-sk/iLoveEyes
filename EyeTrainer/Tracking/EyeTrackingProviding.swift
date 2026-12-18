import Foundation

public protocol EyeTrackingProviding: Sendable {
    var isRealTrueDepth: Bool { get }
    /// Creates a fresh single-consumer sample stream for each new session or calibration.
    func makeSampleStream() -> AsyncStream<GazeSample>
    func start() async
    func stop() async
    func updateCalibration(_ profile: CalibrationProfile) async
    func updateHeadBaseline(yawDegrees: Double, pitchDegrees: Double) async
    func updateSettings(_ settings: GameSettings) async
}
