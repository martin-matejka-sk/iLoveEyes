import Foundation

public enum RoundOutcome: Sendable, Equatable {
    case hit(side: GazeSide)
    case miss(chosen: GazeSide, correct: GazeSide)
    case timeout(correct: GazeSide)

    public var scoreDelta: Int {
        switch self {
        case .hit: return 1
        case .miss, .timeout: return 0
        }
    }
}

public enum PauseReason: Sendable, Equatable {
    case userRequested
    case headMisaligned(issue: HeadAlignmentIssue, recoveryProgress: Double)

    public var message: String {
        switch self {
        case .userRequested:
            return "Cvičenie je pozastavené"
        case .headMisaligned(let issue, let progress):
            return progress > 0 ? "Super, drž polohu…" : issue.instruction
        }
    }
}

public enum GazeTestStep: Sendable, Equatable {
    case lookLeft(progress: Double)
    case lookRight(progress: Double)
    case complete
}

public enum ResumeTarget: Sendable, Equatable {
    case calibration
    case gazeTest(step: GazeTestStep)
    case reading(roundIndex: Int, question: QuizQuestion, remainingTime: TimeInterval)
}

public struct SessionStats: Sendable, Equatable {
    public var score: Int = 0
    public var roundsCompleted: Int = 0
    public var hits: Int = 0
    public var misses: Int = 0
    public var timeouts: Int = 0
    public var totalExerciseSeconds: TimeInterval = 0

    public var accuracyPercent: Int {
        guard roundsCompleted > 0 else { return 0 }
        return Int((Double(hits) / Double(roundsCompleted) * 100.0).rounded())
    }

    public init(
        score: Int = 0,
        roundsCompleted: Int = 0,
        hits: Int = 0,
        misses: Int = 0,
        timeouts: Int = 0,
        totalExerciseSeconds: TimeInterval = 0
    ) {
        self.score = score
        self.roundsCompleted = roundsCompleted
        self.hits = hits
        self.misses = misses
        self.timeouts = timeouts
        self.totalExerciseSeconds = totalExerciseSeconds
    }
}

public enum GamePhase: Sendable, Equatable {
    case idle
    case calibration(progress: Double)
    /// Interactive 5-second live micro-test (Look far Left -> ✓ -> Look far Right -> ✓).
    case gazeTest(step: GazeTestStep)
    /// Prominent 2-second Mix-mode block transition card (e.g. Eyes -> Neck -> Back).
    case exerciseTransition(nextRoundIndex: Int, exercise: RoundExerciseType, remainingTime: TimeInterval)
    /// Reading phase (default 5s): question is displayed while counting down to answering.
    case reading(roundIndex: Int, question: QuizQuestion, remainingTime: TimeInterval)
    /// Answering phase (default 3s): after `detectionGraceDelay`, majority gaze time chooses ÁNO (left) or NIE (right).
    case answering(
        roundIndex: Int,
        question: QuizQuestion,
        remainingTime: TimeInterval,
        elapsedTime: TimeInterval,
        isInGracePeriod: Bool,
        liveDetectedSide: GazeSide?,
        isHeadTurnWarning: Bool
    )
    /// Displays the 50/50 split result (Green / Yellow+Green / Red).
    case roundResult(roundIndex: Int, question: QuizQuestion, outcome: RoundOutcome)
    case paused(reason: PauseReason, resumeTarget: ResumeTarget)
    case sessionSummary(SessionStats)
}
