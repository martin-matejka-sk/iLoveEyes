import Foundation

public enum DifficultyMode: String, CaseIterable, Sendable, Codable, Identifiable {
    case adaptive
    case level1
    case level2
    case level3

    public var id: String { rawValue }

    public var startingLevel: Int {
        switch self {
        case .adaptive, .level1: return 1
        case .level2: return 2
        case .level3: return 3
        }
    }

    public func label(lang: AppLanguage) -> String {
        switch self {
        case .adaptive: return L10n.t(.difficultyAdaptive, lang: lang)
        case .level1: return "L1"
        case .level2: return "L2"
        case .level3: return "L3"
        }
    }
}

/// Configuration for local eye-break reminder notifications with work-hours window.
public struct ReminderSettings: Sendable, Equatable, Codable {
    public var isEnabled: Bool
    /// Minutes between reminders (e.g. 20, 45, 60).
    public var intervalMinutes: Int
    /// Workday start hour in 24h local time (0...23).
    public var startHour: Int
    /// Workday end hour in 24h local time (1...23).
    public var endHour: Int
    /// When true, schedules reminders Monday–Friday only.
    public var weekdaysOnly: Bool

    public init(
        isEnabled: Bool = false,
        intervalMinutes: Int = 45,
        startHour: Int = 9,
        endHour: Int = 17,
        weekdaysOnly: Bool = true
    ) {
        self.isEnabled = isEnabled
        self.intervalMinutes = intervalMinutes
        self.startHour = startHour
        self.endHour = endHour
        self.weekdaysOnly = weekdaysOnly
    }
}

public struct GameSettings: Sendable, Equatable, Codable {
    /// Seconds to read the quiz question before answering (default 5s, configurable).
    public var readingInterval: TimeInterval

    /// Active answering interval during which the player looks Left (NO) or Right (YES).
    public var answeringInterval: TimeInterval

    /// Grace window at the start of the answering interval before eye-side accumulation starts (0.5–1.0s).
    public var detectionGraceDelay: TimeInterval

    /// Total rounds in a session; `nil` means endless mode.
    public var totalRounds: Int?

    /// Adaptive (L1→L2→L3) or fixed difficulty level (L1, L2, L3).
    public var difficultyMode: DifficultyMode

    /// Active quiz categories. Defaults to Curiosity Gap trivia (Mental Math is opt-in).
    public var selectedCategories: Set<QuizCategory>

    /// Daily eye-break goal (default 5 breaks/day).
    public var dailyBreakGoal: Int

    /// Local break reminder & snooze schedule.
    public var reminder: ReminderSettings

    /// Lowers horizontal gaze threshold and increases smoothing for glasses wearers.
    public var glassesMode: Bool

    /// Enables synthesized zen audio cues.
    public var soundEnabled: Bool

    /// Enables haptic pulses.
    public var hapticsEnabled: Bool

    /// Relative camera-space head rotation limit (degrees) before pausing for head alignment.
    public var headTurnToleranceDegrees: Double

    /// Duration to display the full-screen round result before the next question (1–10s, default 4s).
    public var resultDisplayDuration: TimeInterval

    /// Active UI & quiz question language (13 supported languages).
    public var language: AppLanguage

    /// Optional live sensor diagnostics HUD (gaze bar, head angle, face distance).
    public var showDiagnosticsHUD: Bool

    public init(
        readingInterval: TimeInterval = 5.0,
        answeringInterval: TimeInterval = 3.0,
        detectionGraceDelay: TimeInterval = 0.75,
        totalRounds: Int? = 8,
        difficultyMode: DifficultyMode = .adaptive,
        selectedCategories: Set<QuizCategory> = QuizCategory.defaultTriviaSelection,
        dailyBreakGoal: Int = 5,
        reminder: ReminderSettings = ReminderSettings(),
        glassesMode: Bool = false,
        soundEnabled: Bool = true,
        hapticsEnabled: Bool = true,
        headTurnToleranceDegrees: Double = 18.0,
        resultDisplayDuration: TimeInterval = 4.0,
        language: AppLanguage = .systemDefault,
        showDiagnosticsHUD: Bool = false
    ) {
        self.readingInterval = readingInterval
        self.answeringInterval = answeringInterval
        self.detectionGraceDelay = detectionGraceDelay
        self.totalRounds = totalRounds
        self.difficultyMode = difficultyMode
        self.selectedCategories = selectedCategories.isEmpty ? QuizCategory.defaultTriviaSelection : selectedCategories
        self.dailyBreakGoal = max(1, dailyBreakGoal)
        self.reminder = reminder
        self.glassesMode = glassesMode
        self.soundEnabled = soundEnabled
        self.hapticsEnabled = hapticsEnabled
        self.headTurnToleranceDegrees = headTurnToleranceDegrees
        self.resultDisplayDuration = resultDisplayDuration
        self.language = language
        self.showDiagnosticsHUD = showDiagnosticsHUD
    }
}
