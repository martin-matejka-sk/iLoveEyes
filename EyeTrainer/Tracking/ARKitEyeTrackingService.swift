import ARKit
import Foundation
import simd

/// ARKit TrueDepth horizontal eye tracking service.
/// Computes camera-relative head pose & screen framing so moving your hand with the phone
/// does not cause false head-turn lockouts.
public final class ARKitEyeTrackingService: EyeTrackingProviding, @unchecked Sendable {
    public var isRealTrueDepth: Bool { true }

    public static var isSupported: Bool {
        ARFaceTrackingConfiguration.isSupported
    }

    private let sessionQueue = DispatchQueue(label: "com.eyetrainer.arkit.session", qos: .userInteractive)
    private var continuation: AsyncStream<GazeSample>.Continuation?
    private var session: ARSession?
    private var delegateProxy: DelegateProxy?
    private var processor: GazeSignalProcessor

    public init(
        calibration: CalibrationProfile = .default,
        settings: GameSettings = GameSettings()
    ) {
        self.processor = GazeSignalProcessor(calibration: calibration, settings: settings)
    }

    deinit {
        continuation?.finish()
    }

    public func makeSampleStream() -> AsyncStream<GazeSample> {
        AsyncStream<GazeSample>(bufferingPolicy: .bufferingNewest(4)) { [weak self] newContinuation in
            self?.sessionQueue.async { [weak self] in
                self?.continuation?.finish()
                self?.continuation = newContinuation
            }
        }
    }

    public func start() async {
        await withCheckedContinuation { (done: CheckedContinuation<Void, Never>) in
            sessionQueue.async { [weak self] in
                guard let self else {
                    done.resume()
                    return
                }
                guard ARFaceTrackingConfiguration.isSupported else {
                    done.resume()
                    return
                }

                let arSession = self.session ?? ARSession()
                let proxy = DelegateProxy { [weak self] observation in
                    guard let self else { return }
                    let sample = self.processor.process(observation)
                    self.continuation?.yield(sample)
                }

                arSession.delegate = proxy
                arSession.delegateQueue = self.sessionQueue

                let config = ARFaceTrackingConfiguration()
                config.isLightEstimationEnabled = false
                if ARFaceTrackingConfiguration.supportedNumberOfTrackedFaces >= 1 {
                    config.maximumNumberOfTrackedFaces = 1
                }

                self.session = arSession
                self.delegateProxy = proxy
                self.processor.resetSmoothing()
                arSession.run(config, options: [.resetTracking, .removeExistingAnchors])
                done.resume()
            }
        }
    }

    public func stop() async {
        await withCheckedContinuation { (done: CheckedContinuation<Void, Never>) in
            sessionQueue.async { [weak self] in
                self?.session?.pause()
                self?.delegateProxy = nil
                self?.continuation?.finish()
                self?.continuation = nil
                done.resume()
            }
        }
    }

    public func updateCalibration(_ profile: CalibrationProfile) async {
        await withCheckedContinuation { (done: CheckedContinuation<Void, Never>) in
            sessionQueue.async { [weak self] in
                self?.processor.updateCalibration(profile)
                done.resume()
            }
        }
    }

    public func updateHeadBaseline(yawDegrees: Double, pitchDegrees: Double) async {
        await withCheckedContinuation { (done: CheckedContinuation<Void, Never>) in
            sessionQueue.async { [weak self] in
                self?.processor.updateHeadBaseline(yawDegrees: yawDegrees, pitchDegrees: pitchDegrees)
                done.resume()
            }
        }
    }

    public func updateSettings(_ settings: GameSettings) async {
        await withCheckedContinuation { (done: CheckedContinuation<Void, Never>) in
            sessionQueue.async { [weak self] in
                self?.processor.updateSettings(settings)
                done.resume()
            }
        }
    }
}

private final class DelegateProxy: NSObject, ARSessionDelegate {
    private let onObservation: (RawFaceObservation) -> Void

    init(onObservation: @escaping (RawFaceObservation) -> Void) {
        self.onObservation = onObservation
    }

    func session(_ session: ARSession, didUpdate frame: ARFrame) {
        let timestamp = frame.timestamp
        guard let faceAnchor = frame.anchors.compactMap({ $0 as? ARFaceAnchor }).first else {
            let lost = RawFaceObservation(
                timestamp: timestamp,
                isTracked: false,
                gazeYaw: 0,
                lookLeftBlend: 0,
                lookRightBlend: 0,
                blinkLeft: 0,
                blinkRight: 0,
                headYawDegrees: 0,
                headPitchDegrees: 0,
                faceScreenX: 0.5,
                faceScreenY: 0.5,
                faceDistanceCm: 0
            )
            onObservation(lost)
            return
        }

        onObservation(extractObservation(from: faceAnchor, frame: frame, timestamp: timestamp))
    }

    private func extractObservation(
        from anchor: ARFaceAnchor,
        frame: ARFrame,
        timestamp: TimeInterval
    ) -> RawFaceObservation {
        // ARFaceAnchor mirrored face space:
        // +X points toward the user's RIGHT (screen RIGHT / ÁNO),
        // -X points toward the user's LEFT  (screen LEFT / NIE).
        let leftDir = simd_float3(
            anchor.leftEyeTransform.columns.2.x,
            anchor.leftEyeTransform.columns.2.y,
            anchor.leftEyeTransform.columns.2.z
        )
        let rightDir = simd_float3(
            anchor.rightEyeTransform.columns.2.x,
            anchor.rightEyeTransform.columns.2.y,
            anchor.rightEyeTransform.columns.2.z
        )
        let avgDir = simd_normalize(leftDir + rightDir)
        let gazeYaw = Double(atan2(avgDir.x, max(0.001, avgDir.z)))

        // ARKit blendShapes use mirrored viewer perspective:
        // Looking RIGHT (screen right / ÁNO) = eyeLookOutLeft + eyeLookInRight.
        // Looking LEFT  (screen left  / NIE) = eyeLookInLeft  + eyeLookOutRight.
        let shapes = anchor.blendShapes
        let lookOutLeft = shapes[.eyeLookOutLeft]?.doubleValue ?? 0
        let lookInRight = shapes[.eyeLookInRight]?.doubleValue ?? 0
        let lookInLeft = shapes[.eyeLookInLeft]?.doubleValue ?? 0
        let lookOutRight = shapes[.eyeLookOutRight]?.doubleValue ?? 0

        let lookScreenRight = (lookOutLeft + lookInRight) * 0.5
        let lookScreenLeft = (lookInLeft + lookOutRight) * 0.5

        let blinkL = shapes[.eyeBlinkLeft]?.doubleValue ?? 0
        let blinkR = shapes[.eyeBlinkRight]?.doubleValue ?? 0

        // Portrait-oriented camera-relative face transform (+X = screen right/YES, +Y = up, +Z = into screen).
        let viewMatrix = frame.camera.viewMatrix(for: .portrait)
        let faceInPortraitCam = simd_mul(viewMatrix, anchor.transform)
        let faceFwdInCam = simd_float3(
            faceInPortraitCam.columns.2.x,
            faceInPortraitCam.columns.2.y,
            faceInPortraitCam.columns.2.z
        )
        let faceUpInCam = simd_float3(
            faceInPortraitCam.columns.1.x,
            faceInPortraitCam.columns.1.y,
            faceInPortraitCam.columns.1.z
        )
        // Turning head right (YES) moves nose toward +X_view -> left < 0 (NO), right > 0 (YES).
        let headYawDeg = Double(atan2(faceFwdInCam.x, max(0.001, faceFwdInCam.z))) * 180.0 / .pi
        let headPitchDeg = Double(atan2(faceFwdInCam.y, max(0.001, faceFwdInCam.z))) * 180.0 / .pi
        // Tilting right ear toward right shoulder (YES) moves crown (+Y_face) toward +X_view -> left < 0 (NO), right > 0 (YES).
        let headRollDeg = Double(atan2(faceUpInCam.x, max(0.001, faceUpInCam.y))) * 180.0 / .pi

        // Distance from camera to face in cm.
        let facePosInCam = faceInPortraitCam.columns.3
        let distanceCm = Double(abs(facePosInCam.z)) * 100.0

        // Normalized portrait screen framing (0...1: 0 = left/NO, 1 = right/YES).
        let faceWorldPos = simd_float3(
            anchor.transform.columns.3.x,
            anchor.transform.columns.3.y,
            anchor.transform.columns.3.z
        )
        let projected = frame.camera.projectPoint(
            faceWorldPos,
            orientation: .portrait,
            viewportSize: CGSize(width: 1.0, height: 1.0)
        )
        let screenX = Double(projected.x)
        let screenY = Double(projected.y)

        return RawFaceObservation(
            timestamp: timestamp,
            isTracked: anchor.isTracked,
            gazeYaw: gazeYaw,
            lookLeftBlend: lookScreenLeft,
            lookRightBlend: lookScreenRight,
            blinkLeft: blinkL,
            blinkRight: blinkR,
            headYawDegrees: headYawDeg,
            headPitchDegrees: headPitchDeg,
            headRollDegrees: headRollDeg,
            faceScreenX: screenX,
            faceScreenY: screenY,
            faceDistanceCm: distanceCm
        )
    }
}
