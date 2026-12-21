import Foundation

/// Pure, Sendable horizontal gaze signal processor.
/// Fuses eyeball yaw (`leftEyeTransform`/`rightEyeTransform`) with horizontal blendShapes
/// (`eyeLookIn`/`eyeLookOut`), evaluates camera-space head alignment, and applies EMA smoothing.
public struct GazeSignalProcessor: Sendable {
    public private(set) var calibration: CalibrationProfile
    public private(set) var settings: GameSettings

    private var smoothedX: Double = 0
    private var hasInitializedSmoothing: Bool = false
    private var currentZone: GazeZone = .center

    /// Reference horizontal gaze deflection (radians) corresponding to normalized +/-1.0.
    private let horizontalFullScaleRadians: Double = 0.24
    /// Reference horizontal blendShape difference corresponding to normalized +/-1.0.
    private let horizontalFullScaleBlend: Double = 0.58

    public init(
        calibration: CalibrationProfile = .default,
        settings: GameSettings = GameSettings()
    ) {
        self.calibration = calibration
        self.settings = settings
    }

    public mutating func updateCalibration(_ profile: CalibrationProfile) {
        self.calibration = profile
        self.hasInitializedSmoothing = false
        self.currentZone = .center
    }

    /// Gently updates the neutral head pose baseline without resetting eye smoothing.
    public mutating func updateHeadBaseline(yawDegrees: Double, pitchDegrees: Double) {
        self.calibration = CalibrationProfile(
            centerGazeYaw: calibration.centerGazeYaw,
            centerHorizontalBlend: calibration.centerHorizontalBlend,
            centerHeadYawDegrees: yawDegrees,
            centerHeadPitchDegrees: pitchDegrees,
            centerHeadRollDegrees: calibration.centerHeadRollDegrees,
            centerFaceScreenX: calibration.centerFaceScreenX
        )
    }

    public mutating func updateSettings(_ newSettings: GameSettings) {
        self.settings = newSettings
    }

    public mutating func resetSmoothing() {
        smoothedX = 0
        hasInitializedSmoothing = false
        currentZone = .center
    }

    public mutating func process(_ obs: RawFaceObservation) -> GazeSample {
        guard obs.isTracked else {
            return GazeSample(
                timestamp: obs.timestamp,
                isFaceTracked: false,
                isBlinking: false,
                normalizedX: smoothedX,
                zone: currentZone,
                headDeltaDegrees: 0,
                isHeadTurnedBeyondLimit: false,
                alignmentIssue: .faceNotVisible,
                faceScreenX: obs.faceScreenX,
                faceScreenY: obs.faceScreenY,
                faceDistanceCm: obs.faceDistanceCm,
                rawObservation: obs
            )
        }

        // 1. Camera-relative head rotation (anti-cheat).
        let headYawDelta = obs.headYawDegrees - calibration.centerHeadYawDegrees
        let headPitchDelta = obs.headPitchDegrees - calibration.centerHeadPitchDegrees
        let headDelta = hypot(headYawDelta, headPitchDelta)
        let isHeadTurned = headDelta > settings.headTurnToleranceDegrees

        // 2. Head framing & distance alignment check (for directional guidance).
        let alignmentIssue = evaluateAlignment(obs: obs, isHeadTurned: isHeadTurned)

        // 3. Blink detection.
        let avgBlink = (obs.blinkLeft + obs.blinkRight) * 0.5
        let isBlinking = avgBlink > 0.72 && obs.blinkLeft > 0.60 && obs.blinkRight > 0.60

        // 4. Fused horizontal gaze signal: 50% eyeball yaw + 50% eyeLookIn/Out blendShapes.
        let yawNorm = (obs.gazeYaw - calibration.centerGazeYaw) / horizontalFullScaleRadians
        let rawBlend = (obs.lookRightBlend - obs.lookLeftBlend) - calibration.centerHorizontalBlend
        let blendNorm = rawBlend / horizontalFullScaleBlend
        let rawX = clamp(yawNorm * 0.50 + blendNorm * 0.50, min: -1.3, max: 1.3)

        // 5. EMA smoothing (frozen during blinks).
        let alpha = settings.glassesMode ? 0.22 : 0.32
        if !hasInitializedSmoothing {
            smoothedX = rawX
            hasInitializedSmoothing = true
        } else if !isBlinking {
            smoothedX = alpha * rawX + (1.0 - alpha) * smoothedX
        }

        // 6. Responsive Left / Center / Right classification with hysteresis.
        if !isBlinking {
            currentZone = classifyZone(x: smoothedX, previous: currentZone)
        }

        return GazeSample(
            timestamp: obs.timestamp,
            isFaceTracked: true,
            isBlinking: isBlinking,
            normalizedX: clamp(smoothedX, min: -1.0, max: 1.0),
            zone: currentZone,
            headDeltaDegrees: headDelta,
            isHeadTurnedBeyondLimit: isHeadTurned,
            alignmentIssue: alignmentIssue,
            faceScreenX: obs.faceScreenX,
            faceScreenY: obs.faceScreenY,
            faceDistanceCm: obs.faceDistanceCm,
            rawObservation: obs
        )
    }

    private func evaluateAlignment(obs: RawFaceObservation, isHeadTurned: Bool) -> HeadAlignmentIssue? {
        if obs.faceDistanceCm < 20.0 {
            return .moveFarther
        }
        if obs.faceDistanceCm > 68.0 {
            return .moveCloser
        }
        if obs.faceScreenX < 0.24 {
            return .moveRight
        }
        if obs.faceScreenX > 0.76 {
            return .moveLeft
        }
        if obs.faceScreenY < 0.22 {
            return .moveDown
        }
        if obs.faceScreenY > 0.78 {
            return .moveUp
        }
        if isHeadTurned {
            return .straightenHead
        }
        return nil
    }

    private func classifyZone(x: Double, previous: GazeZone) -> GazeZone {
        // Slightly more responsive horizontal thresholds for comfortable eye stretching.
        let enterThreshold = settings.glassesMode ? 0.20 : 0.26
        let exitThreshold = enterThreshold - 0.07

        if case .side(let prevSide) = previous {
            if (x * prevSide.horizontalSign) >= exitThreshold {
                return .side(prevSide)
            }
        }

        if x <= -enterThreshold {
            return .side(.left)
        } else if x >= enterThreshold {
            return .side(.right)
        }

        return .center
    }

    private func clamp(_ value: Double, min minVal: Double, max maxVal: Double) -> Double {
        Swift.max(minVal, Swift.min(maxVal, value))
    }
}
