import XCTest
@testable import EyeTrainer

@MainActor
final class GameEngineTests: XCTestCase {

    func testBundledQuestionBanksLoadRebalancedQuestionsAcross3LevelsInAll13Languages() {
        XCTAssertEqual(AppLanguage.allCases.count, 13)

        for lang in AppLanguage.allCases {
            let bank = QuestionBank.loadBundled(language: lang, persistCooldown: false)
            XCTAssertGreaterThanOrEqual(bank.allQuestions.count, 890, "Expected rebalanced bank for \(lang.rawValue)")

            let totalTrue = bank.allQuestions.filter(\.answer).count
            let ratio = Double(totalTrue) / Double(bank.allQuestions.count)
            XCTAssertTrue((0.45...0.55).contains(ratio), "Imbalanced T/F ratio \(ratio) for \(lang.rawValue)")

            for lvl in 1...3 {
                let lvlQuestions = bank.allQuestions.filter { $0.level == lvl }
                let trueCount = lvlQuestions.filter(\.answer).count
                let falseQuestions = lvlQuestions.filter { !$0.answer }
                XCTAssertGreaterThan(trueCount, 50, "Expected populated L\(lvl) true pool for \(lang.rawValue)")
                XCTAssertGreaterThan(falseQuestions.count, 50, "Expected populated L\(lvl) false pool for \(lang.rawValue)")
                XCTAssertTrue(
                    falseQuestions.allSatisfy { !($0.explanation?.isEmpty ?? true) },
                    "Every NO question must have a localized explanation in L\(lvl) (\(lang.rawValue))"
                )
            }
        }

        // Verify per-level draw & streak balancer never exceeds 3 identical answers in a row
        let skBank = QuestionBank.loadBundled(language: .sk, persistCooldown: false)
        var lastAnswer: Bool?
        var currentStreak = 0
        var maxStreak = 0
        for i in 0..<300 {
            let targetLevel = (i % 3) + 1
            let q = skBank.nextQuestion(level: targetLevel)
            XCTAssertEqual(q.level, targetLevel)
            if q.answer == lastAnswer {
                currentStreak += 1
            } else {
                lastAnswer = q.answer
                currentStreak = 1
            }
            maxStreak = max(maxStreak, currentStreak)
        }
        XCTAssertLessThanOrEqual(maxStreak, 3, "QuestionBank must cap identical answer streaks at 3")
    }

    func testAdaptiveDifficultyLevelsUpAndDown() {
        let tracker = StubEyeTrackingService()
        let feedback = SpyFeedback()
        let q = QuizQuestion(id: 1, text: "Test", answer: true, category: "Math", level: 1)
        let settings = GameSettings(
            readingInterval: 0.5,
            answeringInterval: 1.0,
            detectionGraceDelay: 0.2,
            totalRounds: 10,
            difficultyMode: .adaptive,
            resultDisplayDuration: 0.2
        )
        let engine = GameEngine(
            trackingService: tracker,
            feedback: feedback,
            settings: settings,
            questionProvider: { q }
        )

        engine.startSession(skipCalibration: true)
        XCTAssertEqual(engine.currentLevel, 1)

        var t: TimeInterval = 0
        feed(engine: engine, zone: .center, t: &t, duration: 0.1)

        // 2 consecutive hits -> Level 2
        for _ in 0..<2 {
            feed(engine: engine, zone: .center, t: &t, duration: 0.5)
            feed(engine: engine, zone: .side(.right), t: &t, duration: 1.0)
            feed(engine: engine, zone: .center, t: &t, duration: 0.2)
        }
        XCTAssertEqual(engine.currentLevel, 2)

        // 2 more consecutive hits -> Level 3
        for _ in 0..<2 {
            feed(engine: engine, zone: .center, t: &t, duration: 0.5)
            feed(engine: engine, zone: .side(.right), t: &t, duration: 1.0)
            feed(engine: engine, zone: .center, t: &t, duration: 0.2)
        }
        XCTAssertEqual(engine.currentLevel, 3)

        // 2 consecutive misses -> steps back down to Level 2
        for _ in 0..<2 {
            feed(engine: engine, zone: .center, t: &t, duration: 0.5)
            feed(engine: engine, zone: .side(.left), t: &t, duration: 1.0)
            feed(engine: engine, zone: .center, t: &t, duration: 0.2)
        }
        XCTAssertEqual(engine.currentLevel, 2)
    }

    func testQuizHitMissAndTimeoutScoring() {
        let tracker = StubEyeTrackingService()
        let feedback = SpyFeedback()
        let sampleQuestion = QuizQuestion(
            id: 1,
            text: "Je Canberra hlavným mestom Austrálie?",
            answer: true, // correctSide == .right (ÁNO)
            category: "Geografia"
        )
        let settings = GameSettings(
            readingInterval: 1.0,
            answeringInterval: 2.0,
            detectionGraceDelay: 0.5,
            totalRounds: 3,
            resultDisplayDuration: 0.5
        )
        let engine = GameEngine(
            trackingService: tracker,
            feedback: feedback,
            settings: settings,
            questionProvider: { sampleQuestion }
        )

        engine.startSession(skipCalibration: true)
        var t: TimeInterval = 0
        feed(engine: engine, zone: .center, t: &t, duration: 0.1)

        // Round 1: 1s reading -> 2s answering looking Right (ÁNO) -> Hit (+1)
        feed(engine: engine, zone: .center, t: &t, duration: 1.0)
        feed(engine: engine, zone: .side(.right), t: &t, duration: 2.0)
        XCTAssertEqual(
            engine.phase,
            .roundResult(roundIndex: 1, question: sampleQuestion, outcome: .hit(side: .right))
        )
        XCTAssertEqual(engine.stats.score, 1)
        XCTAssertTrue(feedback.events.contains(.roundHit))

        // Result -> Round 2 reading -> answering looking Left (NIE) -> Miss (0)
        feed(engine: engine, zone: .center, t: &t, duration: 0.5)
        feed(engine: engine, zone: .center, t: &t, duration: 1.0)
        feed(engine: engine, zone: .side(.left), t: &t, duration: 2.0)
        XCTAssertEqual(
            engine.phase,
            .roundResult(roundIndex: 2, question: sampleQuestion, outcome: .miss(chosen: .left, correct: .right))
        )
        XCTAssertEqual(engine.stats.score, 1)
        XCTAssertTrue(feedback.events.contains(.roundMiss))

        // Result -> Round 3 reading -> stays center -> Timeout (0 pts, no negative score)
        feed(engine: engine, zone: .center, t: &t, duration: 0.5)
        feed(engine: engine, zone: .center, t: &t, duration: 1.0)
        feed(engine: engine, zone: .center, t: &t, duration: 2.0)
        XCTAssertEqual(
            engine.phase,
            .roundResult(roundIndex: 3, question: sampleQuestion, outcome: .timeout(correct: .right))
        )
        XCTAssertEqual(engine.stats.score, 1)
        XCTAssertTrue(feedback.events.contains(.roundTimeout))

        // Result -> SessionSummary
        feed(engine: engine, zone: .center, t: &t, duration: 0.5)
        if case .sessionSummary(let stats) = engine.phase {
            XCTAssertEqual(stats.roundsCompleted, 3)
            XCTAssertEqual(stats.hits, 1)
            XCTAssertEqual(stats.misses, 1)
            XCTAssertEqual(stats.timeouts, 1)
            XCTAssertEqual(stats.score, 1)
        } else {
            XCTFail("Expected sessionSummary, got \(engine.phase)")
        }
    }

    func testGraceDelayAndMajorityTimeAwardPointEvenWithBriefDriftOrBlink() {
        let tracker = StubEyeTrackingService()
        let feedback = SpyFeedback()
        let falseQuestion = QuizQuestion(
            id: 2,
            text: "Je číslo 91 prvočíslo?",
            answer: false, // correctSide == .left (NIE)
            category: "Matematika"
        )
        let settings = GameSettings(
            readingInterval: 1.0,
            answeringInterval: 3.0,
            detectionGraceDelay: 0.75,
            totalRounds: 5,
            resultDisplayDuration: 0.5
        )
        let engine = GameEngine(
            trackingService: tracker,
            feedback: feedback,
            settings: settings,
            questionProvider: { falseQuestion }
        )

        engine.startSession(skipCalibration: true)
        var t: TimeInterval = 0
        feed(engine: engine, zone: .center, t: &t, duration: 0.1)
        feed(engine: engine, zone: .center, t: &t, duration: 1.0) // finish reading

        // During first 0.7s grace period: looking right is ignored
        feed(engine: engine, zone: .side(.right), t: &t, duration: 0.7)
        // Remaining 2.3s: 1.6s on .left (NIE), 0.3s blinking, 0.4s center -> majority is .left!
        feed(engine: engine, zone: .side(.left), t: &t, duration: 1.0)
        feed(engine: engine, zone: .center, t: &t, duration: 0.3, blinking: true)
        feed(engine: engine, zone: .center, t: &t, duration: 0.4)
        feed(engine: engine, zone: .side(.left), t: &t, duration: 0.6)

        XCTAssertEqual(
            engine.phase,
            .roundResult(roundIndex: 1, question: falseQuestion, outcome: .hit(side: .left))
        )
        XCTAssertEqual(engine.stats.score, 1)
    }

    func testHeadTurnWarningDoesNotAwardPointsIfEntireRoundHeadTurned() {
        let tracker = StubEyeTrackingService()
        let feedback = SpyFeedback()
        let question = QuizQuestion(id: 3, text: "Test", answer: true, category: "Test")
        let settings = GameSettings(
            readingInterval: 1.0,
            answeringInterval: 2.0,
            detectionGraceDelay: 0.5,
            totalRounds: 5
        )
        let engine = GameEngine(
            trackingService: tracker,
            feedback: feedback,
            settings: settings,
            questionProvider: { question }
        )

        engine.startSession(skipCalibration: true)
        var t: TimeInterval = 0
        feed(engine: engine, zone: .center, t: &t, duration: 0.1)
        feed(engine: engine, zone: .center, t: &t, duration: 1.0)

        feed(engine: engine, zone: .side(.left), t: &t, duration: 2.0, headTurned: true)

        XCTAssertTrue(feedback.events.contains(.headTurnWarning))
        XCTAssertEqual(
            engine.phase,
            .roundResult(roundIndex: 1, question: question, outcome: .timeout(correct: .right))
        )
    }

    func testHeadMisalignmentAutoPausesAndAutoResumesAfterCentering() {
        let tracker = StubEyeTrackingService()
        let feedback = SpyFeedback()
        let question = QuizQuestion(id: 4, text: "Test", answer: true, category: "Test")
        let settings = GameSettings(
            readingInterval: 5.0,
            answeringInterval: 3.0,
            totalRounds: 5
        )
        let engine = GameEngine(
            trackingService: tracker,
            feedback: feedback,
            settings: settings,
            questionProvider: { question }
        )

        engine.startSession(skipCalibration: true)
        var t: TimeInterval = 0
        feed(engine: engine, zone: .center, t: &t, duration: 0.2)

        // Head drifts too low -> triggers auto-pause with .moveUp instruction after 0.45s
        feed(engine: engine, zone: .center, t: &t, duration: 0.6, alignmentIssue: .moveUp)
        if case .paused(reason: .headMisaligned(let issue, _), _) = engine.phase {
            XCTAssertEqual(issue, .moveUp)
        } else {
            XCTFail("Expected paused with headMisaligned(.moveUp), got \(engine.phase)")
        }

        // User centers head -> after 0.5s centered, quiz auto-resumes into reading
        feed(engine: engine, zone: .center, t: &t, duration: 0.6, alignmentIssue: nil)
        if case .reading(let roundIndex, _, _) = engine.phase {
            XCTAssertEqual(roundIndex, 1)
        } else {
            XCTFail("Expected auto-resume into reading, got \(engine.phase)")
        }
    }

    func testProlongedEyesClosedAutoPausesQuiz() {
        let tracker = StubEyeTrackingService()
        let feedback = SpyFeedback()
        let question = QuizQuestion(id: 5, text: "Test", answer: true, category: "Test")
        let engine = GameEngine(
            trackingService: tracker,
            feedback: feedback,
            settings: GameSettings(),
            questionProvider: { question }
        )

        engine.startSession(skipCalibration: true)
        var t: TimeInterval = 0
        feed(engine: engine, zone: .center, t: &t, duration: 0.2)

        // Eyes closed/not detected for > 1.2s -> auto-pauses with .eyesNotDetected
        feed(engine: engine, zone: .center, t: &t, duration: 1.4, blinking: true)
        if case .paused(reason: .headMisaligned(let issue, _), _) = engine.phase {
            XCTAssertEqual(issue, .eyesNotDetected)
        } else {
            XCTFail("Expected paused(.eyesNotDetected), got \(engine.phase)")
        }
    }

    func testSecondSessionReceivesFreshStreamWithoutFreezing() async throws {
        let mock = MockEyeTrackingService()
        let feedback = SpyFeedback()
        let engine = GameEngine(trackingService: mock, feedback: feedback)

        // Session 1
        engine.startSession(skipCalibration: false)
        try await Task.sleep(nanoseconds: 250_000_000)
        XCTAssertNotNil(engine.latestSample)
        engine.stopSession()

        // Session 2 on the same tracking service must still receive fresh samples and advance calibration!
        engine.startSession(skipCalibration: false)
        try await Task.sleep(nanoseconds: 350_000_000)
        if case .calibration(let progress) = engine.phase {
            XCTAssertGreaterThan(progress, 0.0, "Second session must receive samples and advance calibration")
        } else if case .reading = engine.phase {
            // Already completed calibration — also valid!
        } else {
            XCTFail("Unexpected phase in second session: \(engine.phase)")
        }
        engine.stopSession()
    }

    // MARK: - Helpers

    private func feed(
        engine: GameEngine,
        zone: GazeZone,
        t: inout TimeInterval,
        duration: TimeInterval,
        step: TimeInterval = 0.1,
        blinking: Bool = false,
        headTurned: Bool = false,
        tracked: Bool = true,
        alignmentIssue: HeadAlignmentIssue? = nil
    ) {
        let steps = max(1, Int((duration / step).rounded()))
        for _ in 0..<steps {
            t += step
            let sample = GazeSample(
                timestamp: t,
                isFaceTracked: tracked,
                isBlinking: blinking,
                normalizedX: 0,
                zone: zone,
                headDeltaDegrees: headTurned ? 22.0 : 0.0,
                isHeadTurnedBeyondLimit: headTurned,
                alignmentIssue: alignmentIssue
            )
            engine.process(sample: sample)
        }
    }
}

private final class StubEyeTrackingService: EyeTrackingProviding, @unchecked Sendable {
    var isRealTrueDepth: Bool { false }

    func makeSampleStream() -> AsyncStream<GazeSample> {
        AsyncStream { _ in }
    }

    func start() async {}
    func stop() async {}
    func updateCalibration(_ profile: CalibrationProfile) async {}
    func updateHeadBaseline(yawDegrees: Double, pitchDegrees: Double) async {}
    func updateSettings(_ settings: GameSettings) async {}
}

@MainActor
private final class SpyFeedback: FeedbackProviding {
    var events: [FeedbackEvent] = []

    func updateSettings(_ settings: GameSettings) {}

    func trigger(_ event: FeedbackEvent) {
        events.append(event)
    }
}
