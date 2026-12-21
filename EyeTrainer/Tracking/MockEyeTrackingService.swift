import Foundation
import os

/// Simulator-friendly mock horizontal eye tracking service driven by touch/drag gestures.
public final class MockEyeTrackingService: EyeTrackingProviding, @unchecked Sendable {
    public var isRealTrueDepth: Bool { false }

    private struct State: Sendable {
        var targetX: Double = 0
        var isFaceTracked: Bool = true
        var isHeadTurned: Bool = false
        var mockOffsetX: Double = 0.5
        var mockOffsetY: Double = 0.5
        var simulatedExercise: RoundExerciseType = .eyeGaze
        var blinkUntil: TimeInterval = 0
        var processor = GazeSignalProcessor()
        var isRunning: Bool = false
        var continuation: AsyncStream<GazeSample>.Continuation?
    }

    private let stateLock = OSAllocatedUnfairLock(initialState: State())
    private var loopTask: Task<Void, Never>?

    public init(settings: GameSettings = GameSettings()) {
        stateLock.withLock { $0.processor.updateSettings(settings) }
    }

    deinit {
        loopTask?.cancel()
        stateLock.withLock { $0.continuation?.finish() }
    }

    public func makeSampleStream() -> AsyncStream<GazeSample> {
        AsyncStream<GazeSample>(bufferingPolicy: .bufferingNewest(4)) { [weak self] newContinuation in
            self?.stateLock.withLock { state in
                state.continuation?.finish()
                state.continuation = newContinuation
            }
        }
    }

    public func start() async {
        stopLoop()
        stateLock.withLock {
            $0.isRunning = true
            $0.processor.resetSmoothing()
        }

        let startTime = ProcessInfo.processInfo.systemUptime
        loopTask = Task.detached(priority: .high) { [weak self] in
            while !Task.isCancelled {
                guard let self else { break }
                let now = ProcessInfo.processInfo.systemUptime - startTime
                let (sample, cont) = self.produceSampleAndContinuation(timestamp: now)
                cont?.yield(sample)
                try? await Task.sleep(nanoseconds: 16_666_667)
            }
        }
    }

    public func stop() async {
        stopLoop()
        stateLock.withLock {
            $0.isRunning = false
            $0.continuation?.finish()
            $0.continuation = nil
        }
    }

    public func updateCalibration(_ profile: CalibrationProfile) async {
        stateLock.withLock { $0.processor.updateCalibration(profile) }
    }

    public func updateHeadBaseline(yawDegrees: Double, pitchDegrees: Double) async {
        stateLock.withLock { $0.processor.updateHeadBaseline(yawDegrees: yawDegrees, pitchDegrees: pitchDegrees) }
    }

    public func updateSettings(_ settings: GameSettings) async {
        stateLock.withLock { $0.processor.updateSettings(settings) }
    }

    // MARK: - Interactive Controls for Simulator UI

    public func setTouchGaze(normalizedX: Double) {
        stateLock.withLock {
            $0.targetX = max(-1.2, min(1.2, normalizedX))
        }
    }

    public func resetGazeToCenter() {
        setTouchGaze(normalizedX: 0)
    }

    public func triggerBlink(duration: TimeInterval = 0.25) {
        let now = ProcessInfo.processInfo.systemUptime
        stateLock.withLock {
            $0.blinkUntil = now + duration
        }
    }

    public func setHeadTurned(_ turned: Bool) {
        stateLock.withLock { $0.isHeadTurned = turned }
    }

    public func setFaceTracked(_ tracked: Bool) {
        stateLock.withLock { $0.isFaceTracked = tracked }
    }

    public func setMockFaceOffset(screenX: Double, screenY: Double) {
        stateLock.withLock {
            $0.mockOffsetX = screenX
            $0.mockOffsetY = screenY
        }
    }

    public func setSimulatedExercise(_ exercise: RoundExerciseType) {
        stateLock.withLock { $0.simulatedExercise = exercise }
    }

    private func stopLoop() {
        loopTask?.cancel()
        loopTask = nil
    }

    private func produceSampleAndContinuation(
        timestamp: TimeInterval
    ) -> (GazeSample, AsyncStream<GazeSample>.Continuation?) {
        let uptime = ProcessInfo.processInfo.systemUptime
        return stateLock.withLock { state in
            let isBlinking = uptime < state.blinkUntil
            let headYaw: Double
            let headRoll: Double
            let screenX: Double

            switch state.simulatedExercise {
            case .eyeGaze:
                headYaw = state.isHeadTurned ? (state.processor.settings.headTurnToleranceDegrees + 6.0) : 0.0
                headRoll = 0.0
                screenX = state.mockOffsetX
            case .neckTilt:
                headYaw = 0.0
                headRoll = state.targetX * 26.0
                screenX = state.mockOffsetX
            case .neckTurn:
                headYaw = state.targetX * 34.0
                headRoll = 0.0
                screenX = state.mockOffsetX
            case .backSideBend:
                headYaw = 0.0
                headRoll = state.targetX * 16.0
                screenX = max(0.05, min(0.95, 0.5 + state.targetX * 0.18))
            }

            let gazeYaw = state.simulatedExercise == .eyeGaze ? (state.targetX * 0.24) : 0.0
            let lookRight = (state.simulatedExercise == .eyeGaze && state.targetX > 0) ? min(1.0, state.targetX * 0.58) : 0.0
            let lookLeft = (state.simulatedExercise == .eyeGaze && state.targetX < 0) ? min(1.0, abs(state.targetX) * 0.58) : 0.0
            let blinkVal = isBlinking ? 0.95 : 0.05

            let raw = RawFaceObservation(
                timestamp: timestamp,
                isTracked: state.isFaceTracked,
                gazeYaw: gazeYaw,
                lookLeftBlend: lookLeft,
                lookRightBlend: lookRight,
                blinkLeft: blinkVal,
                blinkRight: blinkVal,
                headYawDegrees: headYaw,
                headPitchDegrees: 0.0,
                headRollDegrees: headRoll,
                faceScreenX: screenX,
                faceScreenY: state.mockOffsetY,
                faceDistanceCm: 40.0
            )
            return (state.processor.process(raw), state.continuation)
        }
    }
}
