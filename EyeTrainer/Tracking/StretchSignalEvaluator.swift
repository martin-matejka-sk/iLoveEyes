import Foundation

/// Pure, stateless evaluation result for a single stretch frame.
public struct StretchEvaluation: Sendable, Equatable {
    /// Normalized deflection in `-1.0...1.0` (-1.0 = full Left/NO, +1.0 = full Right/YES).
    public let normalizedDeflection: Double
    public let detectedSide: GazeSide?
    public let isReturnedToCenter: Bool

    public static let neutral = StretchEvaluation(
        normalizedDeflection: 0,
        detectedSide: nil,
        isReturnedToCenter: true
    )
}

/// Evaluates neck tilt (`headRoll`), neck turn (`headYaw`), and seated torso side-bend
/// (`faceScreenX` + `headRoll`) from `ARFaceAnchor` observations and filters alignment pauses.
public enum StretchSignalEvaluator {
    // Comfortable ergonomic thresholds for office stretching
    public static let neckTiltEnterDegrees: Double = 13.0
    public static let neckTiltFullScaleDegrees: Double = 22.0
    public static let neckTiltCenterDegrees: Double = 7.0

    public static let neckTurnEnterDegrees: Double = 20.0
    public static let neckTurnFullScaleDegrees: Double = 32.0
    public static let neckTurnCenterDegrees: Double = 10.0

    public static let backBendMinScreenShift: Double = 0.10
    public static let backBendFullScaleShift: Double = 0.16
    public static let backBendCenterScreenShift: Double = 0.06
    public static let backBendCenterRollDegrees: Double = 8.0

    public static func evaluate(
        sample: GazeSample,
        calibration: CalibrationProfile,
        exercise: RoundExerciseType
    ) -> StretchEvaluation {
        guard sample.isFaceTracked else {
            return .neutral
        }

        switch exercise {
        case .eyeGaze:
            let side: GazeSide? = {
                if case .side(let s) = sample.zone { return s }
                return nil
            }()
            return StretchEvaluation(
                normalizedDeflection: sample.normalizedX,
                detectedSide: side,
                isReturnedToCenter: side == nil
            )

        case .neckTilt, .neckTurn:
            // Combined neck detection: seamlessly accepts BOTH ear-to-shoulder tilt (`headRoll`)
            // AND gentle left/right head rotation (`headYaw`), using whichever deflection is stronger.
            guard let obs = sample.rawObservation else { return .neutral }
            let rollDelta = obs.headRollDegrees - calibration.centerHeadRollDegrees
            let yawDelta = obs.headYawDegrees - calibration.centerHeadYawDegrees

            let rollNorm = clamp(rollDelta / neckTiltFullScaleDegrees, min: -1.0, max: 1.0)
            let yawNorm = clamp(yawDelta / neckTurnFullScaleDegrees, min: -1.0, max: 1.0)
            let norm = abs(rollNorm) >= abs(yawNorm) ? rollNorm : yawNorm

            let rollSide: GazeSide? = rollDelta <= -neckTiltEnterDegrees ? .left : (rollDelta >= neckTiltEnterDegrees ? .right : nil)
            let yawSide: GazeSide? = yawDelta <= -neckTurnEnterDegrees ? .left : (yawDelta >= neckTurnEnterDegrees ? .right : nil)

            let side: GazeSide?
            if let rs = rollSide, let ys = yawSide {
                side = abs(rollNorm) >= abs(yawNorm) ? rs : ys
            } else {
                side = rollSide ?? yawSide
            }

            let isCentered = abs(rollDelta) <= neckTiltCenterDegrees && abs(yawDelta) <= neckTurnCenterDegrees
            return StretchEvaluation(
                normalizedDeflection: norm,
                detectedSide: side,
                isReturnedToCenter: isCentered
            )

        case .backSideBend:
            let screenXDelta = sample.faceScreenX - calibration.centerFaceScreenX
            let rollDelta = (sample.rawObservation?.headRollDegrees ?? calibration.centerHeadRollDegrees) - calibration.centerHeadRollDegrees

            // Require genuine lateral torso displacement (faceScreenX shift), lightly reinforced by torso roll.
            let lateralNorm = screenXDelta / backBendFullScaleShift
            let rollAssist = (rollDelta / 20.0) * 0.25
            let combined = clamp(lateralNorm * 0.85 + rollAssist, min: -1.0, max: 1.0)

            let side: GazeSide?
            if screenXDelta <= -backBendMinScreenShift {
                side = .left
            } else if screenXDelta >= backBendMinScreenShift {
                side = .right
            } else {
                side = nil
            }

            let isCentered = abs(screenXDelta) <= backBendCenterScreenShift && abs(rollDelta) <= backBendCenterRollDegrees
            return StretchEvaluation(
                normalizedDeflection: combined,
                detectedSide: side,
                isReturnedToCenter: isCentered
            )
        }
    }

    /// Returns `true` when head roll, head yaw, and horizontal torso framing are all back in upright center.
    public static func isUprightCenter(
        sample: GazeSample,
        calibration: CalibrationProfile
    ) -> Bool {
        guard sample.isFaceTracked, let obs = sample.rawObservation else { return false }
        let rollDelta = abs(obs.headRollDegrees - calibration.centerHeadRollDegrees)
        let yawDelta = abs(obs.headYawDegrees - calibration.centerHeadYawDegrees)
        let screenXDelta = abs(sample.faceScreenX - calibration.centerFaceScreenX)
        return rollDelta <= backBendCenterRollDegrees
            && yawDelta <= neckTurnCenterDegrees
            && screenXDelta <= backBendCenterScreenShift
    }

    /// Filters `GazeSample.alignmentIssue` so intentional neck/torso stretches never trigger false pauses.
    public static func effectiveAlignmentIssue(
        for exercise: RoundExerciseType,
        sample: GazeSample
    ) -> HeadAlignmentIssue? {
        guard sample.isFaceTracked else { return .faceNotVisible }

        switch exercise {
        case .eyeGaze:
            return sample.alignmentIssue

        case .neckTilt, .neckTurn:
            if sample.faceDistanceCm < 18.0 { return .moveFarther }
            if sample.faceDistanceCm > 82.0 { return .moveCloser }
            if sample.faceScreenX < 0.12 { return .moveRight }
            if sample.faceScreenX > 0.88 { return .moveLeft }
            if sample.faceScreenY < 0.16 { return .moveDown }
            if sample.faceScreenY > 0.84 { return .moveUp }
            return nil

        case .backSideBend:
            if sample.faceDistanceCm < 18.0 { return .moveFarther }
            if sample.faceDistanceCm > 95.0 { return .moveCloser }
            return nil
        }
    }

    private static func clamp(_ value: Double, min minVal: Double, max maxVal: Double) -> Double {
        Swift.max(minVal, Swift.min(maxVal, value))
    }
}
