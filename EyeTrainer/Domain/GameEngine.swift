import Foundation
import Observation

@MainActor
@Observable
public final class GameEngine {
    public private(set) var phase: GamePhase = .idle
    public private(set) var stats: SessionStats = SessionStats()
    public private(set) var latestSample: GazeSample?
    public private(set) var calibrationProfile: CalibrationProfile = .default
    public private(set) var totalAvailableQuestions: Int
    public private(set) var categoryQuestionCounts: [QuizCategory: Int]
    public private(set) var currentLevel: Int = 1
    public private(set) var hadTrackingIssueInSession: Bool = false

    public var onSettingsChanged: (@MainActor (GameSettings) -> Void)?
    public var onCalibrationSaved: (@MainActor (CalibrationProfile) -> Void)?
    public var onSessionCompleted: (@MainActor (SessionStats, Bool) -> Void)?

    public var settings: GameSettings {
        didSet {
            feedback.updateSettings(settings)
            if customQuestionProvider == nil {
                if oldValue.language != settings.language {
                    let bank = QuestionBank.loadBundled(
                        language: settings.language,
                        categories: settings.selectedCategories
                    )
                    self.questionBank = bank
                    self.totalAvailableQuestions = bank.filteredQuestions.count
                    self.categoryQuestionCounts = bank.countsByCategory()
                } else if oldValue.selectedCategories != settings.selectedCategories {
                    let bank = questionBank.filtered(by: settings.selectedCategories)
                    self.questionBank = bank
                    self.totalAvailableQuestions = bank.filteredQuestions.count
                }
            }
            onSettingsChanged?(settings)
            let updated = settings
            let tracker = trackingService
            Task {
                await tracker.updateSettings(updated)
            }
        }
    }

    public var isUsingRealTrueDepth: Bool {
        trackingService.isRealTrueDepth
    }

    private var trackingService: any EyeTrackingProviding
    private let feedback: any FeedbackProviding
    private var questionBank: QuestionBank
    private let customQuestionProvider: (@Sendable () -> QuizQuestion)?

    private var streamTask: Task<Void, Never>?
    private var stopTask: Task<Void, Never>?
    private var calibrationCollector = CalibrationCollector()

    // Internal timing & majority-vote accumulators
    private var lastTimestamp: TimeInterval?
    private var resultElapsed: TimeInterval = 0
    private var leftGazeSeconds: TimeInterval = 0
    private var rightGazeSeconds: TimeInterval = 0
    private var centerGazeSeconds: TimeInterval = 0
    private var lastCountdownBeepSecond: Int = 0

    // Adaptive difficulty streaks
    private var consecutiveHits: Int = 0
    private var consecutiveMisses: Int = 0

    // Head & eye alignment pause/recovery state
    private var misalignmentElapsed: TimeInterval = 0
    private var eyesClosedElapsed: TimeInterval = 0
    private var alignmentRecoveryElapsed: TimeInterval = 0
    private var lastHeadWarningTime: TimeInterval = -10
    private var isStandaloneCalibration: Bool = false
    private var shouldRunGazeTestAfterCalibration: Bool = false
    private var gazeTestHoldElapsed: TimeInterval = 0
    private var gazeTestCompleteElapsed: TimeInterval = 0
    private var alignmentPauseCountInSession: Int = 0

    // Silent head-pose re-baselining samples collected during each reading phase
    private var readingHeadYawSum: Double = 0
    private var readingHeadPitchSum: Double = 0
    private var readingHeadSampleCount: Int = 0

    private let misalignmentDebounce: TimeInterval = 0.45
    private let eyesNotDetectedDebounce: TimeInterval = 1.20
    private let alignmentRecoveryDuration: TimeInterval = 0.50
    private let headWarningCooldown: TimeInterval = 1.50
    private let gazeTestHoldRequired: TimeInterval = 0.55
    private let gazeTestCompleteDisplay: TimeInterval = 0.75

    /// Minimum fraction of active detection time spent on a side to count as a valid answer.
    private let minimumSideRatio: Double = 0.35

    public init(
        trackingService: any EyeTrackingProviding,
        feedback: any FeedbackProviding,
        settings: GameSettings = GameSettings(),
        calibrationProfile: CalibrationProfile = .default,
        questionBank: QuestionBank? = nil,
        questionProvider: (@Sendable () -> QuizQuestion)? = nil
    ) {
        self.trackingService = trackingService
        self.feedback = feedback
        self.settings = settings
        self.calibrationProfile = calibrationProfile
        let resolvedBank = questionBank ?? QuestionBank.loadBundled(
            language: settings.language,
            categories: settings.selectedCategories
        )
        self.questionBank = resolvedBank
        self.totalAvailableQuestions = resolvedBank.filteredQuestions.count
        self.categoryQuestionCounts = resolvedBank.countsByCategory()
        self.customQuestionProvider = questionProvider
        self.feedback.updateSettings(settings)
    }

    public func replaceTrackingService(_ newService: any EyeTrackingProviding) {
        stopSession()
        self.trackingService = newService
    }

    public func startSession(skipCalibration: Bool = false, includeGazeTest: Bool = false) {
        streamTask?.cancel()
        resetInternalTimers()
        stats = SessionStats()
        calibrationCollector.reset()
        isStandaloneCalibration = false
        shouldRunGazeTestAfterCalibration = includeGazeTest
        hadTrackingIssueInSession = false
        alignmentPauseCountInSession = 0
        currentLevel = settings.difficultyMode.startingLevel
        consecutiveHits = 0
        consecutiveMisses = 0

        if skipCalibration {
            if includeGazeTest {
                startGazeTest()
            } else {
                startReading(roundIndex: 1)
            }
        } else {
            phase = .calibration(progress: 0)
        }

        beginTrackingStream(applyExistingCalibration: skipCalibration)
    }

    /// Runs a standalone 1.5s center calibration (triggered from Settings) and returns to idle when done.
    public func startStandaloneCalibration() {
        streamTask?.cancel()
        resetInternalTimers()
        calibrationCollector.reset()
        isStandaloneCalibration = true
        phase = .calibration(progress: 0)
        beginTrackingStream(applyExistingCalibration: false)
    }

    private func beginTrackingStream(applyExistingCalibration: Bool) {
        let tracker = trackingService
        let currentSettings = settings
        let currentCalibration = calibrationProfile
        let pendingStop = stopTask
        stopTask = nil

        streamTask = Task { [weak self] in
            // Ensure any in-flight stop() finishes before opening a new stream & starting ARSession.
            await pendingStop?.value
            guard !Task.isCancelled else { return }

            let sampleStream = tracker.makeSampleStream()
            await tracker.updateSettings(currentSettings)
            if applyExistingCalibration {
                await tracker.updateCalibration(currentCalibration)
            }
            await tracker.start()

            for await sample in sampleStream {
                guard let self, !Task.isCancelled else { break }
                self.process(sample: sample)
            }
        }
    }

    public func stopSession() {
        streamTask?.cancel()
        streamTask = nil
        let tracker = trackingService
        let prevStop = stopTask
        stopTask = Task {
            await prevStop?.value
            await tracker.stop()
        }
        phase = .idle
        resetInternalTimers()
    }

    public func finishSessionEarly() {
        streamTask?.cancel()
        streamTask = nil
        let tracker = trackingService
        let prevStop = stopTask
        stopTask = Task {
            await prevStop?.value
            await tracker.stop()
        }
        let finishedStats = stats
        let hadIssue = hadTrackingIssueInSession
        phase = .sessionSummary(finishedStats)
        if finishedStats.roundsCompleted > 0 {
            onSessionCompleted?(finishedStats, hadIssue)
        }
    }

    public func pauseByUser() {
        guard let target = currentResumeTarget() else { return }
        phase = .paused(reason: .userRequested, resumeTarget: target)
    }

    public func resumeFromPause() {
        guard case .paused(_, let target) = phase else { return }
        misalignmentElapsed = 0
        eyesClosedElapsed = 0
        alignmentRecoveryElapsed = 0
        restore(target: target)
    }

    /// Deterministic state machine step (also driven directly by unit tests).
    public func process(sample: GazeSample) {
        latestSample = sample

        let dt: TimeInterval
        if let prev = lastTimestamp {
            dt = max(0, min(sample.timestamp - prev, 0.25))
        } else {
            dt = 0
        }
        lastTimestamp = sample.timestamp

        switch phase {
        case .reading, .answering, .roundResult:
            stats.totalExerciseSeconds += dt
        default:
            break
        }

        if handleHeadAlignmentIfNeeded(sample: sample, dt: dt) {
            return
        }

        switch phase {
        case .idle, .sessionSummary:
            break

        case .paused(let reason, let target):
            if case .headMisaligned(let prevIssue, _) = reason {
                if let activeIssue = sample.alignmentIssue {
                    alignmentRecoveryElapsed = 0
                    phase = .paused(
                        reason: .headMisaligned(issue: activeIssue, recoveryProgress: 0),
                        resumeTarget: target
                    )
                } else {
                    alignmentRecoveryElapsed += dt
                    let progress = min(1.0, alignmentRecoveryElapsed / alignmentRecoveryDuration)
                    if alignmentRecoveryElapsed >= alignmentRecoveryDuration - 1e-6 {
                        if let obs = sample.rawObservation {
                            applySilentHeadBaseline(yaw: obs.headYawDegrees, pitch: obs.headPitchDegrees)
                        }
                        resumeFromPause()
                    } else {
                        phase = .paused(
                            reason: .headMisaligned(issue: prevIssue, recoveryProgress: progress),
                            resumeTarget: target
                        )
                    }
                }
            }

        case .calibration:
            handleCalibration(sample: sample, dt: dt)

        case .gazeTest(let step):
            handleGazeTest(sample: sample, dt: dt, step: step)

        case .reading(let roundIndex, let question, let remainingTime):
            handleReading(
                sample: sample,
                dt: dt,
                roundIndex: roundIndex,
                question: question,
                remainingTime: remainingTime
            )

        case .answering(let roundIndex, let question, let remainingTime, let elapsedTime, _, _, _):
            handleAnswering(
                sample: sample,
                dt: dt,
                roundIndex: roundIndex,
                question: question,
                remainingTime: remainingTime,
                elapsedTime: elapsedTime
            )

        case .roundResult(let roundIndex, _, _):
            resultElapsed += dt
            if resultElapsed >= settings.resultDisplayDuration - 1e-6 {
                advanceAfterResult(completedRoundIndex: roundIndex)
            }
        }
    }

    // MARK: - Phase Handlers

    private func handleCalibration(sample: GazeSample, dt: TimeInterval) {
        switch calibrationCollector.ingest(observation: sample.rawObservation, dt: dt) {
        case .inProgress(let progress):
            phase = .calibration(progress: progress)

        case .completed(let profile):
            calibrationProfile = profile
            onCalibrationSaved?(profile)
            feedback.trigger(.calibrationComplete)
            let tracker = trackingService
            Task {
                await tracker.updateCalibration(profile)
            }
            if isStandaloneCalibration {
                isStandaloneCalibration = false
                stopSession()
            } else if shouldRunGazeTestAfterCalibration {
                shouldRunGazeTestAfterCalibration = false
                startGazeTest()
            } else {
                startReading(roundIndex: 1)
            }
        }
    }

    private func startGazeTest() {
        gazeTestHoldElapsed = 0
        gazeTestCompleteElapsed = 0
        phase = .gazeTest(step: .lookLeft(progress: 0))
    }

    private func handleGazeTest(sample: GazeSample, dt: TimeInterval, step: GazeTestStep) {
        switch step {
        case .lookLeft:
            if !sample.isBlinking && !sample.isHeadTurnedBeyondLimit && sample.zone == .side(.left) {
                gazeTestHoldElapsed += dt
            } else {
                gazeTestHoldElapsed = max(0, gazeTestHoldElapsed - dt * 0.5)
            }
            let progress = min(1.0, gazeTestHoldElapsed / gazeTestHoldRequired)
            if gazeTestHoldElapsed >= gazeTestHoldRequired - 1e-6 {
                gazeTestHoldElapsed = 0
                feedback.trigger(.roundHit)
                phase = .gazeTest(step: .lookRight(progress: 0))
            } else {
                phase = .gazeTest(step: .lookLeft(progress: progress))
            }

        case .lookRight:
            if !sample.isBlinking && !sample.isHeadTurnedBeyondLimit && sample.zone == .side(.right) {
                gazeTestHoldElapsed += dt
            } else {
                gazeTestHoldElapsed = max(0, gazeTestHoldElapsed - dt * 0.5)
            }
            let progress = min(1.0, gazeTestHoldElapsed / gazeTestHoldRequired)
            if gazeTestHoldElapsed >= gazeTestHoldRequired - 1e-6 {
                gazeTestHoldElapsed = 0
                gazeTestCompleteElapsed = 0
                feedback.trigger(.calibrationComplete)
                phase = .gazeTest(step: .complete)
            } else {
                phase = .gazeTest(step: .lookRight(progress: progress))
            }

        case .complete:
            gazeTestCompleteElapsed += dt
            if gazeTestCompleteElapsed >= gazeTestCompleteDisplay - 1e-6 {
                startReading(roundIndex: 1)
            }
        }
    }

    private func handleReading(
        sample: GazeSample,
        dt: TimeInterval,
        roundIndex: Int,
        question: QuizQuestion,
        remainingTime: TimeInterval
    ) {
        // Silently accumulate neutral head pose while user reads the question in the center.
        if sample.alignmentIssue == nil, let obs = sample.rawObservation {
            readingHeadYawSum += obs.headYawDegrees
            readingHeadPitchSum += obs.headPitchDegrees
            readingHeadSampleCount += 1
        }

        let updatedRemaining = remainingTime - dt
        let wholeSecond = Int(ceil(max(0, updatedRemaining)))

        if wholeSecond > 0 && wholeSecond <= 3 && wholeSecond != lastCountdownBeepSecond {
            lastCountdownBeepSecond = wholeSecond
            feedback.trigger(.countdownTick(secondsLeft: wholeSecond))
        }

        if updatedRemaining <= 1e-6 {
            // Apply silent head re-baseline right before answering begins.
            if readingHeadSampleCount >= 5 {
                let avgYaw = readingHeadYawSum / Double(readingHeadSampleCount)
                let avgPitch = readingHeadPitchSum / Double(readingHeadSampleCount)
                applySilentHeadBaseline(yaw: avgYaw, pitch: avgPitch)
            }
            startAnswering(roundIndex: roundIndex, question: question)
        } else {
            phase = .reading(
                roundIndex: roundIndex,
                question: question,
                remainingTime: updatedRemaining
            )
        }
    }

    private func handleAnswering(
        sample: GazeSample,
        dt: TimeInterval,
        roundIndex: Int,
        question: QuizQuestion,
        remainingTime: TimeInterval,
        elapsedTime: TimeInterval
    ) {
        let updatedElapsed = elapsedTime + dt
        let updatedRemaining = remainingTime - dt
        let grace = min(settings.detectionGraceDelay, settings.answeringInterval * 0.5)
        let isInGrace = updatedElapsed < grace

        if sample.isHeadTurnedBeyondLimit {
            if sample.timestamp - lastHeadWarningTime >= headWarningCooldown {
                lastHeadWarningTime = sample.timestamp
                feedback.trigger(.headTurnWarning)
            }
        }

        if !isInGrace && !sample.isBlinking && !sample.isHeadTurnedBeyondLimit {
            switch sample.zone {
            case .side(.left):
                leftGazeSeconds += dt
            case .side(.right):
                rightGazeSeconds += dt
            case .center:
                centerGazeSeconds += dt
            }
        }

        if updatedRemaining <= 1e-6 {
            evaluateQuizRound(roundIndex: roundIndex, question: question)
            return
        }

        let liveSide: GazeSide? = {
            guard !isInGrace else { return nil }
            if case .side(let s) = sample.zone { return s }
            return nil
        }()

        phase = .answering(
            roundIndex: roundIndex,
            question: question,
            remainingTime: updatedRemaining,
            elapsedTime: updatedElapsed,
            isInGracePeriod: isInGrace,
            liveDetectedSide: liveSide,
            isHeadTurnWarning: sample.isHeadTurnedBeyondLimit
        )
    }

    private func evaluateQuizRound(roundIndex: Int, question: QuizQuestion) {
        let totalActive = leftGazeSeconds + rightGazeSeconds + centerGazeSeconds

        let chosenSide: GazeSide?
        if totalActive > 0 {
            let maxSideSeconds = max(leftGazeSeconds, rightGazeSeconds)
            if (maxSideSeconds / totalActive) >= minimumSideRatio {
                chosenSide = (leftGazeSeconds >= rightGazeSeconds) ? .left : .right
            } else {
                chosenSide = nil
            }
        } else {
            chosenSide = nil
        }

        let correctSide = question.correctSide
        let outcome: RoundOutcome
        if let chosen = chosenSide {
            outcome = (chosen == correctSide)
                ? .hit(side: chosen)
                : .miss(chosen: chosen, correct: correctSide)
        } else {
            outcome = .timeout(correct: correctSide)
        }

        completeRound(roundIndex: roundIndex, question: question, outcome: outcome)
    }

    private func completeRound(roundIndex: Int, question: QuizQuestion, outcome: RoundOutcome) {
        stats.roundsCompleted += 1
        stats.score += outcome.scoreDelta

        switch outcome {
        case .hit:
            stats.hits += 1
            feedback.trigger(.roundHit)
            if settings.difficultyMode == .adaptive {
                consecutiveHits += 1
                consecutiveMisses = 0
                if consecutiveHits >= 2 {
                    currentLevel = min(3, currentLevel + 1)
                    consecutiveHits = 0
                }
            } else {
                currentLevel = settings.difficultyMode.startingLevel
            }
        case .miss:
            stats.misses += 1
            feedback.trigger(.roundMiss)
            if settings.difficultyMode == .adaptive {
                consecutiveMisses += 1
                consecutiveHits = 0
                if consecutiveMisses >= 2 {
                    currentLevel = max(1, currentLevel - 1)
                    consecutiveMisses = 0
                }
            } else {
                currentLevel = settings.difficultyMode.startingLevel
            }
        case .timeout:
            stats.timeouts += 1
            consecutiveHits = 0
            consecutiveMisses = 0
            feedback.trigger(.roundTimeout)
        }

        resultElapsed = 0
        resetAnswerAccumulators()
        phase = .roundResult(roundIndex: roundIndex, question: question, outcome: outcome)
    }

    private func advanceAfterResult(completedRoundIndex: Int) {
        if let totalRounds = settings.totalRounds, completedRoundIndex >= totalRounds {
            streamTask?.cancel()
            streamTask = nil
            let tracker = trackingService
            let prevStop = stopTask
            stopTask = Task {
                await prevStop?.value
                await tracker.stop()
            }
            let finishedStats = stats
            let hadIssue = hadTrackingIssueInSession
            phase = .sessionSummary(finishedStats)
            onSessionCompleted?(finishedStats, hadIssue)
            return
        }

        startReading(roundIndex: completedRoundIndex + 1)
    }

    private func startReading(roundIndex: Int) {
        resetAnswerAccumulators()
        resetReadingHeadSamples()
        lastCountdownBeepSecond = 0
        let question = customQuestionProvider?() ?? questionBank.nextQuestion(level: currentLevel)
        phase = .reading(
            roundIndex: roundIndex,
            question: question,
            remainingTime: settings.readingInterval
        )
    }

    private func startAnswering(roundIndex: Int, question: QuizQuestion) {
        resetAnswerAccumulators()
        feedback.trigger(.guessingStarted)
        phase = .answering(
            roundIndex: roundIndex,
            question: question,
            remainingTime: settings.answeringInterval,
            elapsedTime: 0,
            isInGracePeriod: settings.detectionGraceDelay > 0,
            liveDetectedSide: nil,
            isHeadTurnWarning: false
        )
    }

    // MARK: - Head Alignment Auto-Pause & Silent Re-Baselining

    private func handleHeadAlignmentIfNeeded(sample: GazeSample, dt: TimeInterval) -> Bool {
        switch phase {
        case .calibration, .gazeTest, .reading, .answering:
            if let issue = sample.alignmentIssue {
                misalignmentElapsed += dt
                eyesClosedElapsed = 0
                if misalignmentElapsed >= misalignmentDebounce, let target = currentResumeTarget() {
                    alignmentRecoveryElapsed = 0
                    alignmentPauseCountInSession += 1
                    if alignmentPauseCountInSession >= 2 {
                        hadTrackingIssueInSession = true
                    }
                    feedback.trigger(.headTurnWarning)
                    phase = .paused(
                        reason: .headMisaligned(issue: issue, recoveryProgress: 0),
                        resumeTarget: target
                    )
                }
                return true
            } else if sample.isBlinking {
                misalignmentElapsed = 0
                eyesClosedElapsed += dt
                if eyesClosedElapsed >= eyesNotDetectedDebounce, let target = currentResumeTarget() {
                    alignmentRecoveryElapsed = 0
                    alignmentPauseCountInSession += 1
                    if alignmentPauseCountInSession >= 2 {
                        hadTrackingIssueInSession = true
                    }
                    feedback.trigger(.headTurnWarning)
                    phase = .paused(
                        reason: .headMisaligned(issue: .eyesNotDetected, recoveryProgress: 0),
                        resumeTarget: target
                    )
                    return true
                }
                return false
            } else {
                misalignmentElapsed = 0
                eyesClosedElapsed = 0
                return false
            }
        default:
            misalignmentElapsed = 0
            eyesClosedElapsed = 0
            return false
        }
    }

    private func applySilentHeadBaseline(yaw: Double, pitch: Double) {
        calibrationProfile = CalibrationProfile(
            centerGazeYaw: calibrationProfile.centerGazeYaw,
            centerHorizontalBlend: calibrationProfile.centerHorizontalBlend,
            centerHeadYawDegrees: yaw,
            centerHeadPitchDegrees: pitch
        )
        let tracker = trackingService
        Task {
            await tracker.updateHeadBaseline(yawDegrees: yaw, pitchDegrees: pitch)
        }
    }

    private func currentResumeTarget() -> ResumeTarget? {
        switch phase {
        case .calibration:
            return .calibration
        case .gazeTest(let step):
            return .gazeTest(step: step)
        case .reading(let roundIndex, let question, let remainingTime):
            return .reading(roundIndex: roundIndex, question: question, remainingTime: remainingTime)
        case .answering(let roundIndex, let question, _, _, _, _, _):
            // Give the user a short 2s re-read when resuming an interrupted answering phase.
            return .reading(roundIndex: roundIndex, question: question, remainingTime: min(2.0, settings.readingInterval))
        default:
            return nil
        }
    }

    private func restore(target: ResumeTarget) {
        switch target {
        case .calibration:
            calibrationCollector.reset()
            phase = .calibration(progress: 0)
        case .gazeTest(let step):
            gazeTestHoldElapsed = 0
            phase = .gazeTest(step: step)
        case .reading(let roundIndex, let question, let remainingTime):
            resetAnswerAccumulators()
            resetReadingHeadSamples()
            lastCountdownBeepSecond = 0
            phase = .reading(roundIndex: roundIndex, question: question, remainingTime: remainingTime)
        }
    }

    private func resetAnswerAccumulators() {
        leftGazeSeconds = 0
        rightGazeSeconds = 0
        centerGazeSeconds = 0
    }

    private func resetReadingHeadSamples() {
        readingHeadYawSum = 0
        readingHeadPitchSum = 0
        readingHeadSampleCount = 0
    }

    private func resetInternalTimers() {
        lastTimestamp = nil
        resultElapsed = 0
        resetAnswerAccumulators()
        resetReadingHeadSamples()
        lastCountdownBeepSecond = 0
        misalignmentElapsed = 0
        eyesClosedElapsed = 0
        alignmentRecoveryElapsed = 0
        gazeTestHoldElapsed = 0
        gazeTestCompleteElapsed = 0
        lastHeadWarningTime = -10
    }
}
