import XCTest
@testable import EyeTrainer

@MainActor
final class StretchFeaturesTests: XCTestCase {

    func testExerciseModeMixScheduleFollowsTopDownBlocks() {
        // 8-round default: 4 Eyes -> 2 Neck (tilt, turn) -> 2 Back
        let eight = (1...8).map { ExerciseMode.mix.exercise(forRound: $0, totalRounds: 8) }
        XCTAssertEqual(
            eight,
            [.eyeGaze, .eyeGaze, .eyeGaze, .eyeGaze, .neckTilt, .neckTurn, .backSideBend, .backSideBend]
        )

        // 5-round short session: 2 Eyes -> 2 Neck -> 1 Back
        let five = (1...5).map { ExerciseMode.mix.exercise(forRound: $0, totalRounds: 5) }
        XCTAssertEqual(five, [.eyeGaze, .eyeGaze, .neckTilt, .neckTurn, .backSideBend])

        // Neck mode alternates tilt and turn
        let neck = (1...4).map { ExerciseMode.neck.exercise(forRound: $0, totalRounds: 8) }
        XCTAssertEqual(neck, [.neckTilt, .neckTurn, .neckTilt, .neckTurn])

        // Endless Mix wraps cleanly on round 9 back to eyeGaze
        XCTAssertEqual(ExerciseMode.mix.exercise(forRound: 9, totalRounds: nil), .eyeGaze)
        XCTAssertEqual(ExerciseMode.mix.exercise(forRound: 13, totalRounds: nil), .neckTilt)
        XCTAssertEqual(ExerciseMode.mix.exercise(forRound: 15, totalRounds: nil), .backSideBend)
    }

    func testStretchSignalEvaluatorClassifiesNeckTiltNeckTurnAndBackSideBend() {
        let cal = CalibrationProfile(
            centerGazeYaw: 0,
            centerHorizontalBlend: 0,
            centerHeadYawDegrees: 2.0,
            centerHeadPitchDegrees: 0.0,
            centerHeadRollDegrees: -1.0,
            centerFaceScreenX: 0.50
        )

        // Neck Tilt Right (+18° delta -> YES / .right)
        let tiltRightSample = makeSample(t: 1.0, headRoll: 17.0)
        let tiltRight = StretchSignalEvaluator.evaluate(sample: tiltRightSample, calibration: cal, exercise: .neckTilt)
        XCTAssertEqual(tiltRight.detectedSide, .right)
        XCTAssertFalse(tiltRight.isReturnedToCenter)

        // Combined Neck detection: head rotation ALSO works during .neckTilt (whichever neck motion feels natural)
        let turnLeftSample = makeSample(t: 1.1, headYaw: -24.0)
        let turnLeft = StretchSignalEvaluator.evaluate(sample: turnLeftSample, calibration: cal, exercise: .neckTilt)
        XCTAssertEqual(turnLeft.detectedSide, .left)
        XCTAssertFalse(turnLeft.isReturnedToCenter)

        // Back Side-Bend requires genuine lateral screenX shift (pure head roll alone must NOT trigger)
        let pureHeadRollOnly = makeSample(t: 1.2, headRoll: 22.0, faceScreenX: 0.51)
        let pureRollEval = StretchSignalEvaluator.evaluate(sample: pureHeadRollOnly, calibration: cal, exercise: .backSideBend)
        XCTAssertNil(pureRollEval.detectedSide)

        // Torso side-bend right (faceScreenX shifted +0.14 right + mild roll -> YES / .right)
        let torsoRightSample = makeSample(t: 1.3, headRoll: 12.0, faceScreenX: 0.64)
        let torsoRight = StretchSignalEvaluator.evaluate(sample: torsoRightSample, calibration: cal, exercise: .backSideBend)
        XCTAssertEqual(torsoRight.detectedSide, .right)
        XCTAssertNil(StretchSignalEvaluator.effectiveAlignmentIssue(for: .backSideBend, sample: torsoRightSample))

        // Neutral upright return
        let neutralSample = makeSample(t: 1.4, headYaw: 2.0, headRoll: -1.0, faceScreenX: 0.50)
        XCTAssertTrue(StretchSignalEvaluator.evaluate(sample: neutralSample, calibration: cal, exercise: .neckTilt).isReturnedToCenter)
        XCTAssertTrue(StretchSignalEvaluator.evaluate(sample: neutralSample, calibration: cal, exercise: .neckTurn).isReturnedToCenter)
        XCTAssertTrue(StretchSignalEvaluator.evaluate(sample: neutralSample, calibration: cal, exercise: .backSideBend).isReturnedToCenter)
    }

    func testHoldToStretchLocksInAfterTwoSecondsAndRequestsReturnToCenter() {
        let tracker = StretchNoOpTracker()
        let feedback = StretchSpyFeedback()
        let q = QuizQuestion(id: 1, text: "Stretch test?", answer: true, category: "Science", level: 1)

        var settings = GameSettings()
        settings.exerciseMode = .neck
        settings.readingInterval = 1.0
        settings.answeringInterval = 3.0
        settings.resultDisplayDuration = 0.5
        settings.totalRounds = 2

        let engine = GameEngine(
            trackingService: tracker,
            feedback: feedback,
            settings: settings,
            questionProvider: { q }
        )

        engine.startSession(skipCalibration: true)
        XCTAssertEqual(engine.currentExercise, .neckTilt)

        var t: TimeInterval = 0
        // Finish 1.0s reading phase (6 frames * 0.2s)
        for _ in 0..<6 {
            t += 0.2
            engine.process(sample: makeSample(t: t, headRoll: 0))
        }
        guard case .answering = engine.phase else {
            return XCTFail("Expected .answering phase, got \(engine.phase)")
        }

        // Advance past 0.45s grace, then hold right tilt (+18°) for 2.0s -> immediate lock-in as .hit(.right)
        for _ in 0..<14 {
            t += 0.2
            engine.process(sample: makeSample(t: t, headRoll: 18.0))
        }
        guard case .roundResult(_, _, .hit(let side)) = engine.phase else {
            return XCTFail("Expected .roundResult(.hit), got \(engine.phase)")
        }
        XCTAssertEqual(side, .right)
        XCTAssertTrue(feedback.events.contains(.stretchZoneEntered))

        // Advance past 0.5s result display -> round 2 starts (.neckTurn) with needsReturnToCenter == true
        for _ in 0..<4 {
            t += 0.2
            engine.process(sample: makeSample(t: t, headRoll: 18.0))
        }
        XCTAssertEqual(engine.currentExercise, .neckTurn)
        XCTAssertTrue(engine.needsReturnToCenter)

        // Returning head to center clears needsReturnToCenter
        t += 0.2
        engine.process(sample: makeSample(t: t, headYaw: 0, headRoll: 0))
        XCTAssertFalse(engine.needsReturnToCenter)
    }

    func testQuestionBankBalancesStretchSidesFiftyFifty() {
        let questions = (1...20).map { i in
            QuizQuestion(id: i, text: "Q\(i)?", answer: i % 2 == 0, category: "Science", level: 1)
        }
        let bank = QuestionBank(questions: questions, language: .en, categories: [.science])
        bank.resetSessionBalance()

        let drawn = (0..<8).map { _ in bank.nextQuestion(level: 1, enforceBalancedSides: true) }
        let trueCount = drawn.filter(\.answer).count
        let falseCount = drawn.filter { !$0.answer }.count
        XCTAssertEqual(trueCount, 4)
        XCTAssertEqual(falseCount, 4)
    }

    func testBackwardCompatibleDecodingDefaultsExerciseModeAndCalibrationFields() throws {
        // Legacy GameSettings payload without `exerciseMode`
        let legacySettingsJSON = """
        {
          "readingInterval": 5.0,
          "answeringInterval": 3.0,
          "detectionGraceDelay": 0.75,
          "totalRounds": 8,
          "difficultyMode": "adaptive",
          "selectedCategories": ["science"],
          "dailyBreakGoal": 5,
          "reminder": {"isEnabled": false, "intervalMinutes": 45, "startHour": 9, "endHour": 17, "weekdaysOnly": true},
          "glassesMode": false,
          "soundEnabled": true,
          "hapticsEnabled": true,
          "headTurnToleranceDegrees": 18.0,
          "resultDisplayDuration": 4.0,
          "language": "sk",
          "showDiagnosticsHUD": false
        }
        """.data(using: .utf8)!
        let decodedSettings = try JSONDecoder().decode(GameSettings.self, from: legacySettingsJSON)
        XCTAssertEqual(decodedSettings.exerciseMode, .eyes)

        // Legacy CalibrationProfile payload without `centerHeadRollDegrees` or `centerFaceScreenX`
        let legacyCalJSON = """
        {
          "centerGazeYaw": 0.02,
          "centerHorizontalBlend": -0.01,
          "centerHeadYawDegrees": 1.0,
          "centerHeadPitchDegrees": -1.5
        }
        """.data(using: .utf8)!
        let decodedCal = try JSONDecoder().decode(CalibrationProfile.self, from: legacyCalJSON)
        XCTAssertEqual(decodedCal.centerHeadRollDegrees, 0.0)
        XCTAssertEqual(decodedCal.centerFaceScreenX, 0.5)
    }

    // MARK: - Helpers

    private func makeSample(
        t: TimeInterval,
        headYaw: Double = 0,
        headPitch: Double = 0,
        headRoll: Double = 0,
        faceScreenX: Double = 0.5
    ) -> GazeSample {
        let raw = RawFaceObservation(
            timestamp: t,
            isTracked: true,
            gazeYaw: 0,
            lookLeftBlend: 0,
            lookRightBlend: 0,
            blinkLeft: 0,
            blinkRight: 0,
            headYawDegrees: headYaw,
            headPitchDegrees: headPitch,
            headRollDegrees: headRoll,
            faceScreenX: faceScreenX,
            faceScreenY: 0.5,
            faceDistanceCm: 42.0
        )
        return GazeSample(
            timestamp: t,
            isFaceTracked: true,
            isBlinking: false,
            normalizedX: 0,
            zone: .center,
            headDeltaDegrees: hypot(headYaw, headPitch),
            isHeadTurnedBeyondLimit: hypot(headYaw, headPitch) > 18.0,
            alignmentIssue: hypot(headYaw, headPitch) > 18.0 ? .straightenHead : nil,
            faceScreenX: faceScreenX,
            faceScreenY: 0.5,
            faceDistanceCm: 42.0,
            rawObservation: raw
        )
    }
}

private final class StretchNoOpTracker: EyeTrackingProviding, @unchecked Sendable {
    var isRealTrueDepth: Bool { false }
    func makeSampleStream() -> AsyncStream<GazeSample> { AsyncStream { _ in } }
    func start() async {}
    func stop() async {}
    func updateCalibration(_ profile: CalibrationProfile) async {}
    func updateHeadBaseline(yawDegrees: Double, pitchDegrees: Double) async {}
    func updateSettings(_ settings: GameSettings) async {}
}

@MainActor
private final class StretchSpyFeedback: FeedbackProviding {
    var events: [FeedbackEvent] = []
    func updateSettings(_ settings: GameSettings) {}
    func trigger(_ event: FeedbackEvent) { events.append(event) }
}
