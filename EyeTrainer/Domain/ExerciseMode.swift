import Foundation

/// Selectable workout mode on HomeView.
public enum ExerciseMode: String, CaseIterable, Sendable, Codable, Identifiable {
    case eyes
    case neck
    case back
    case mix

    public var id: String { rawValue }

    public var symbolName: String {
        switch self {
        case .eyes: return "eye"
        case .neck: return "arrow.left.and.right.circle"
        case .back: return "figure.flexibility"
        case .mix: return "sparkles"
        }
    }

    public func label(lang: AppLanguage) -> String {
        switch self {
        case .eyes: return L10n.t(.modeEyes, lang: lang)
        case .neck: return L10n.t(.modeNeck, lang: lang)
        case .back: return L10n.t(.modeBack, lang: lang)
        case .mix: return L10n.t(.modeMix, lang: lang)
        }
    }

    public func description(lang: AppLanguage) -> String {
        switch self {
        case .eyes: return L10n.t(.modeEyesDesc, lang: lang)
        case .neck: return L10n.t(.modeNeckDesc, lang: lang)
        case .back: return L10n.t(.modeBackDesc, lang: lang)
        case .mix: return L10n.t(.modeMixDesc, lang: lang)
        }
    }

    public var needsStationaryPhoneTip: Bool {
        self == .back || self == .mix
    }

    public var isPostureOnlyCalibration: Bool {
        self == .neck || self == .back
    }

    public func subtitle(lang: AppLanguage) -> String {
        switch self {
        case .eyes: return L10n.t(.subtitleQuiz, lang: lang)
        case .neck: return L10n.t(.subtitleNeck, lang: lang)
        case .back: return L10n.t(.subtitleBack, lang: lang)
        case .mix: return L10n.t(.subtitleMix, lang: lang)
        }
    }

    public func startButtonTitle(lang: AppLanguage) -> String {
        switch self {
        case .eyes: return L10n.t(.startQuiz, lang: lang)
        case .neck: return L10n.t(.startNeckBreak, lang: lang)
        case .back: return L10n.t(.startBackBreak, lang: lang)
        case .mix: return L10n.t(.startMixBreak, lang: lang)
        }
    }

    public func rule2Text(lang: AppLanguage) -> String {
        switch self {
        case .eyes: return L10n.t(.rule2, lang: lang)
        case .neck: return L10n.t(.rule2Neck, lang: lang)
        case .back: return L10n.t(.rule2Back, lang: lang)
        case .mix: return L10n.t(.rule2Mix, lang: lang)
        }
    }

    public func rule3Text(lang: AppLanguage) -> String {
        switch self {
        case .eyes: return L10n.t(.rule3, lang: lang)
        case .neck, .back, .mix: return L10n.t(.rule3Stretch, lang: lang)
        }
    }

    public func summaryTitle(lang: AppLanguage) -> String {
        switch self {
        case .eyes: return L10n.t(.summaryTitle, lang: lang)
        case .neck: return L10n.t(.summaryNeckTitle, lang: lang)
        case .back: return L10n.t(.summaryBackTitle, lang: lang)
        case .mix: return L10n.t(.summaryMixTitle, lang: lang)
        }
    }

    public func summarySubtitle(lang: AppLanguage) -> String {
        switch self {
        case .eyes: return L10n.t(.summarySubtitle, lang: lang)
        case .neck: return L10n.t(.summaryNeckSubtitle, lang: lang)
        case .back: return L10n.t(.summaryBackSubtitle, lang: lang)
        case .mix: return L10n.t(.summaryMixSubtitle, lang: lang)
        }
    }

    /// Resolves the concrete exercise type for a 1-based `roundIndex`.
    public func exercise(forRound roundIndex: Int, totalRounds: Int?) -> RoundExerciseType {
        let round = max(1, roundIndex)
        switch self {
        case .eyes:
            return .eyeGaze
        case .neck:
            return (round % 2 == 1) ? .neckTilt : .neckTurn
        case .back:
            return .backSideBend
        case .mix:
            return Self.mixExercise(forRound: round, totalRounds: totalRounds)
        }
    }

    /// Top-down ergonomic block progression: Eyes -> Neck -> Back.
    private static func mixExercise(forRound round: Int, totalRounds: Int?) -> RoundExerciseType {
        guard let total = totalRounds else {
            // Endless mode repeats the balanced 8-round cycle: 4 Eyes -> 2 Neck -> 2 Back.
            let cycleRound = ((round - 1) % 8) + 1
            return mixExercise(forRound: cycleRound, totalRounds: 8)
        }

        switch total {
        case ...5:
            switch round {
            case 1...2: return .eyeGaze
            case 3: return .neckTilt
            case 4: return .neckTurn
            default: return .backSideBend
            }
        case 6...8:
            switch round {
            case 1...4: return .eyeGaze
            case 5: return .neckTilt
            case 6: return .neckTurn
            default: return .backSideBend
            }
        default:
            // 12 rounds (or larger): 6 Eyes -> 3 Neck -> 3 Back
            let eyeCount = max(2, total / 2)
            let remaining = max(2, total - eyeCount)
            let neckCount = max(1, (remaining + 1) / 2)
            if round <= eyeCount {
                return .eyeGaze
            } else if round <= eyeCount + neckCount {
                let neckOffset = round - eyeCount
                return (neckOffset % 2 == 1) ? .neckTilt : .neckTurn
            } else {
                return .backSideBend
            }
        }
    }
}

/// Concrete physical movement expected during a single quiz round.
public enum RoundExerciseType: String, Sendable, Equatable {
    case eyeGaze
    case neckTilt
    case neckTurn
    case backSideBend

    public var isStretch: Bool {
        self != .eyeGaze
    }

    /// Coarse body group used to trigger prominent Mix-mode block transitions (Eyes -> Neck -> Back).
    public var bodyGroup: ExerciseMode {
        switch self {
        case .eyeGaze: return .eyes
        case .neckTilt, .neckTurn: return .neck
        case .backSideBend: return .back
        }
    }

    public var requiredHoldSeconds: TimeInterval { 2.0 }
    public var minimumFallbackHoldSeconds: TimeInterval { 1.1 }
    public var minimumAnsweringWindow: TimeInterval { 5.0 }

    public var symbolName: String {
        switch self {
        case .eyeGaze: return "eye"
        case .neckTilt, .neckTurn: return "arrow.left.and.right.circle"
        case .backSideBend: return "figure.flexibility"
        }
    }

    public func badgeTitle(lang: AppLanguage) -> String {
        switch self {
        case .eyeGaze: return L10n.t(.exerciseBadgeEyes, lang: lang)
        case .neckTilt, .neckTurn: return L10n.t(.exerciseBadgeNeckCombined, lang: lang)
        case .backSideBend: return L10n.t(.exerciseBadgeBackBend, lang: lang)
        }
    }

    public func movementPrompt(lang: AppLanguage) -> String {
        switch self {
        case .eyeGaze: return L10n.t(.lookPrompt, lang: lang)
        case .neckTilt, .neckTurn: return L10n.t(.promptNeckCombined, lang: lang)
        case .backSideBend: return L10n.t(.promptBackBend, lang: lang)
        }
    }

    public func timeoutMessage(lang: AppLanguage) -> String {
        switch self {
        case .eyeGaze: return L10n.t(.timeoutResult, lang: lang)
        case .neckTilt, .neckTurn: return L10n.t(.timeoutResultNeck, lang: lang)
        case .backSideBend: return L10n.t(.timeoutResultBack, lang: lang)
        }
    }

    public func transitionTitle(lang: AppLanguage) -> String {
        switch self {
        case .eyeGaze: return L10n.t(.transitionNextEyes, lang: lang)
        case .neckTilt, .neckTurn: return L10n.t(.transitionNextNeck, lang: lang)
        case .backSideBend: return L10n.t(.transitionNextBack, lang: lang)
        }
    }
}
