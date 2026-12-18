import XCTest
@testable import EyeTrainer

final class GazeSignalProcessorTests: XCTestCase {

    func testClassifiesLeftCenterAndRight() {
        var processor = GazeSignalProcessor(calibration: .default, settings: GameSettings())

        let center = processor.process(makeObs(t: 0.0, yaw: 0.0))
        XCTAssertEqual(center.zone, .center)

        // Look left
        processor.resetSmoothing()
        var lastLeft: GazeSample!
        for step in 0..<6 {
            lastLeft = processor.process(
                makeObs(t: Double(step) * 0.02, yaw: -0.20, lookLeft: 0.60, lookRight: 0.0)
            )
        }
        XCTAssertEqual(lastLeft.zone, .side(.left))

        // Look right
        processor.resetSmoothing()
        var lastRight: GazeSample!
        for step in 0..<6 {
            lastRight = processor.process(
                makeObs(t: 1.0 + Double(step) * 0.02, yaw: 0.20, lookLeft: 0.0, lookRight: 0.60)
            )
        }
        XCTAssertEqual(lastRight.zone, .side(.right))
    }

    func testGlassesModeLowersHorizontalThreshold() {
        var standardProcessor = GazeSignalProcessor(calibration: .default, settings: GameSettings(glassesMode: false))
        var glassesProcessor = GazeSignalProcessor(calibration: .default, settings: GameSettings(glassesMode: true))

        // Moderate horizontal gaze (~0.23 normalized) — below standard 0.26, above glasses 0.20
        let obs = makeObs(t: 0.1, yaw: 0.055, lookLeft: 0.0, lookRight: 0.13)
        let stdSample = standardProcessor.process(obs)
        let glassesSample = glassesProcessor.process(obs)

        XCTAssertEqual(stdSample.zone, .center)
        XCTAssertEqual(glassesSample.zone, .side(.right))
    }

    func testDetectsHeadPositionAndDistanceAlignmentIssues() {
        var processor = GazeSignalProcessor(calibration: .default, settings: GameSettings(headTurnToleranceDegrees: 18.0))

        let tooHigh = processor.process(makeObs(t: 0.1, yaw: 0, screenX: 0.5, screenY: 0.15, distanceCm: 40))
        XCTAssertEqual(tooHigh.alignmentIssue, .moveDown)

        let tooLow = processor.process(makeObs(t: 0.2, yaw: 0, screenX: 0.5, screenY: 0.85, distanceCm: 40))
        XCTAssertEqual(tooLow.alignmentIssue, .moveUp)

        let tooLeft = processor.process(makeObs(t: 0.3, yaw: 0, screenX: 0.18, screenY: 0.5, distanceCm: 40))
        XCTAssertEqual(tooLeft.alignmentIssue, .moveRight)

        let tooRight = processor.process(makeObs(t: 0.4, yaw: 0, screenX: 0.82, screenY: 0.5, distanceCm: 40))
        XCTAssertEqual(tooRight.alignmentIssue, .moveLeft)

        let tooClose = processor.process(makeObs(t: 0.5, yaw: 0, screenX: 0.5, screenY: 0.5, distanceCm: 16))
        XCTAssertEqual(tooClose.alignmentIssue, .moveFarther)

        let tooFar = processor.process(makeObs(t: 0.6, yaw: 0, screenX: 0.5, screenY: 0.5, distanceCm: 75))
        XCTAssertEqual(tooFar.alignmentIssue, .moveCloser)

        let centered = processor.process(makeObs(t: 0.7, yaw: 0, screenX: 0.5, screenY: 0.5, distanceCm: 40))
        XCTAssertNil(centered.alignmentIssue)
    }

    func testHeadRotationAntiCheatThreshold() {
        let settings = GameSettings(headTurnToleranceDegrees: 12.0)
        var processor = GazeSignalProcessor(calibration: .default, settings: settings)

        let withinLimit = processor.process(makeObs(t: 0.1, yaw: 0.2, headYaw: 9.0, headPitch: 4.0))
        XCTAssertFalse(withinLimit.isHeadTurnedBeyondLimit)

        let overLimit = processor.process(makeObs(t: 0.2, yaw: 0.2, headYaw: 14.0, headPitch: 3.0))
        XCTAssertTrue(overLimit.isHeadTurnedBeyondLimit)
        XCTAssertGreaterThan(overLimit.headDeltaDegrees, 12.0)
    }

    private func makeObs(
        t: TimeInterval,
        yaw: Double,
        lookLeft: Double = 0,
        lookRight: Double = 0,
        blink: Double = 0.05,
        headYaw: Double = 0,
        headPitch: Double = 0,
        screenX: Double = 0.5,
        screenY: Double = 0.5,
        distanceCm: Double = 40.0
    ) -> RawFaceObservation {
        RawFaceObservation(
            timestamp: t,
            isTracked: true,
            gazeYaw: yaw,
            lookLeftBlend: lookLeft,
            lookRightBlend: lookRight,
            blinkLeft: blink,
            blinkRight: blink,
            headYawDegrees: headYaw,
            headPitchDegrees: headPitch,
            faceScreenX: screenX,
            faceScreenY: screenY,
            faceDistanceCm: distanceCm
        )
    }
}
