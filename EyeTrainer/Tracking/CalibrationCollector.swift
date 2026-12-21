import Foundation

/// Fast 1-step (~1.5s) center calibration for neutral horizontal gaze & head pose.
public struct CalibrationCollector: Sendable {
    public static let duration: TimeInterval = 1.5

    private var observations: [RawFaceObservation] = []
    private var elapsed: TimeInterval = 0

    public init() {}

    public mutating func reset() {
        observations.removeAll()
        elapsed = 0
    }

    public enum UpdateResult: Sendable, Equatable {
        case inProgress(Double)
        case completed(CalibrationProfile)
    }

    public mutating func ingest(observation: RawFaceObservation?, dt: TimeInterval) -> UpdateResult {
        let clampedDt = max(0, min(dt, 0.2))
        elapsed += clampedDt

        if let obs = observation, obs.isTracked {
            observations.append(obs)
        }

        let progress = min(1.0, elapsed / Self.duration)
        if elapsed >= Self.duration - 1e-6 {
            return .completed(buildProfile())
        }
        return .inProgress(progress)
    }

    public func buildProfile() -> CalibrationProfile {
        guard !observations.isEmpty else {
            return .default
        }

        let centerYaw = trimmedMean(observations.map(\.gazeYaw))
        let centerBlend = trimmedMean(observations.map { $0.lookRightBlend - $0.lookLeftBlend })
        let centerHeadYaw = trimmedMean(observations.map(\.headYawDegrees))
        let centerHeadPitch = trimmedMean(observations.map(\.headPitchDegrees))
        let centerHeadRoll = trimmedMean(observations.map(\.headRollDegrees))
        let centerScreenX = trimmedMean(observations.map(\.faceScreenX))

        return CalibrationProfile(
            centerGazeYaw: centerYaw,
            centerHorizontalBlend: centerBlend,
            centerHeadYawDegrees: centerHeadYaw,
            centerHeadPitchDegrees: centerHeadPitch,
            centerHeadRollDegrees: centerHeadRoll,
            centerFaceScreenX: centerScreenX
        )
    }

    /// 20% trimmed mean rejects transient blinks or head jitters.
    private func trimmedMean(_ values: [Double]) -> Double {
        guard !values.isEmpty else { return 0 }
        let sorted = values.sorted()
        let count = sorted.count
        if count < 5 {
            return sorted[count / 2]
        }
        let trim = max(1, count / 5)
        let slice = sorted[trim..<(count - trim)]
        guard !slice.isEmpty else { return sorted[count / 2] }
        return slice.reduce(0, +) / Double(slice.count)
    }
}
