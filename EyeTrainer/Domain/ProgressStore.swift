import Foundation
import Observation

/// A single completed eye-break record persisted strictly on-device.
public struct CompletedBreakRecord: Sendable, Equatable, Codable, Identifiable {
    public let id: UUID
    public let date: Date
    public let roundsCompleted: Int
    public let hits: Int
    public let durationSeconds: TimeInterval

    public init(
        id: UUID = UUID(),
        date: Date = Date(),
        roundsCompleted: Int,
        hits: Int,
        durationSeconds: TimeInterval
    ) {
        self.id = id
        self.date = date
        self.roundsCompleted = roundsCompleted
        self.hits = hits
        self.durationSeconds = durationSeconds
    }
}

/// On-device persistence for settings, calibration, onboarding, daily eye-break goals,
/// stress-free Workday Streak (weekends never break it), and StoreKit review throttling.
@MainActor
@Observable
public final class ProgressStore {
    // Stable legacy UserDefaults keys preserved from iLoveEyes so existing users keep
    // all settings, calibration, break history, and Workday Streak after upgrading to iLoveReset.
    private enum Keys {
        static let settings = "iloveeyes.settings.v1"
        static let calibration = "iloveeyes.calibration.v1"
        static let onboardingDone = "iloveeyes.onboardingDone.v1"
        static let history = "iloveeyes.breakHistory.v1"
        static let reviewDates = "iloveeyes.reviewPromptDates.v1"
    }

    private let defaults: UserDefaults
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    public private(set) var hasCompletedOnboarding: Bool
    public private(set) var history: [CompletedBreakRecord]
    public private(set) var reviewPromptDates: [Date]

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.hasCompletedOnboarding = defaults.bool(forKey: Keys.onboardingDone)

        if let data = defaults.data(forKey: Keys.history),
           let decoded = try? JSONDecoder().decode([CompletedBreakRecord].self, from: data) {
            self.history = decoded
        } else {
            self.history = []
        }

        if let data = defaults.data(forKey: Keys.reviewDates),
           let decoded = try? JSONDecoder().decode([Date].self, from: data) {
            self.reviewPromptDates = decoded
        } else {
            self.reviewPromptDates = []
        }
    }

    // MARK: - Settings & Calibration Persistence

    public func loadSettings() -> GameSettings {
        guard let data = defaults.data(forKey: Keys.settings),
              let decoded = try? decoder.decode(GameSettings.self, from: data) else {
            return GameSettings()
        }
        return decoded
    }

    public func saveSettings(_ settings: GameSettings) {
        if let data = try? encoder.encode(settings) {
            defaults.set(data, forKey: Keys.settings)
        }
    }

    public func loadCalibration() -> CalibrationProfile {
        guard let data = defaults.data(forKey: Keys.calibration),
              let decoded = try? decoder.decode(CalibrationProfile.self, from: data) else {
            return .default
        }
        return decoded
    }

    public func saveCalibration(_ profile: CalibrationProfile) {
        if let data = try? encoder.encode(profile) {
            defaults.set(data, forKey: Keys.calibration)
        }
    }

    // MARK: - Onboarding

    public func markOnboardingCompleted() {
        hasCompletedOnboarding = true
        defaults.set(true, forKey: Keys.onboardingDone)
    }

    // MARK: - Session Recording & Metrics

    public func recordCompletedBreak(stats: SessionStats, date: Date = Date()) {
        guard stats.roundsCompleted > 0 else { return }
        let record = CompletedBreakRecord(
            date: date,
            roundsCompleted: stats.roundsCompleted,
            hits: stats.hits,
            durationSeconds: stats.totalExerciseSeconds
        )
        history.append(record)
        // Keep last 400 records (~3+ months of frequent breaks)
        if history.count > 400 {
            history.removeFirst(history.count - 400)
        }
        if let data = try? encoder.encode(history) {
            defaults.set(data, forKey: Keys.history)
        }
    }

    public var totalCompletedSessions: Int {
        history.count
    }

    public func breaksToday(now: Date = Date(), calendar: Calendar = .current) -> Int {
        history.filter { calendar.isDate($0.date, inSameDayAs: now) }.count
    }

    public func totalMinutesThisWeek(now: Date = Date(), calendar: Calendar = .current) -> Int {
        guard let weekAgo = calendar.date(byAdding: .day, value: -6, to: calendar.startOfDay(for: now)) else {
            return 0
        }
        let seconds = history
            .filter { $0.date >= weekAgo }
            .reduce(0.0) { $0 + $1.durationSeconds }
        return Int((seconds / 60.0).rounded())
    }

    /// Consecutive workdays (Mon–Fri) with at least one completed eye break.
    /// Weekends (Saturday & Sunday) never break the streak; breaks done on weekends count as bonus
    /// only if a workday chain exists (or start a 1-day streak if today is a weekend).
    public func workdayStreak(now: Date = Date(), calendar: Calendar = .current) -> Int {
        let activeDays: Set<Date> = Set(history.map { calendar.startOfDay(for: $0.date) })
        guard !activeDays.isEmpty else { return 0 }

        var streak = 0
        var cursor = calendar.startOfDay(for: now)

        // If today has a break, count it and step back; if today has no break yet, allow streak from previous workday.
        if activeDays.contains(cursor) {
            streak += 1
            guard let prev = calendar.date(byAdding: .day, value: -1, to: cursor) else { return streak }
            cursor = prev
        } else {
            guard let prev = calendar.date(byAdding: .day, value: -1, to: cursor) else { return 0 }
            cursor = prev
        }

        // Walk backward up to 365 days
        for _ in 0..<365 {
            let weekday = calendar.component(.weekday, from: cursor)
            let isWeekend = (weekday == 1 || weekday == 7) // Sunday = 1, Saturday = 7

            if activeDays.contains(cursor) {
                streak += 1
            } else if !isWeekend {
                break
            }

            guard let prev = calendar.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = prev
        }

        return streak
    }

    // MARK: - Smart StoreKit Review & iLoveRead Promo Rules

    /// Returns true only after a completed break with good outcome, starting from session 2+,
    /// never after tracking/calibration errors, and strictly capped at max 3 requests per 365 days.
    public func shouldRequestReview(
        stats: SessionStats,
        hadTrackingError: Bool,
        now: Date = Date()
    ) -> Bool {
        guard !hadTrackingError else { return false }
        guard totalCompletedSessions >= 2 else { return false }
        guard stats.roundsCompleted >= 3 && stats.accuracyPercent >= 60 else { return false }

        let oneYearAgo = now.addingTimeInterval(-365 * 24 * 60 * 60)
        let recent = reviewPromptDates.filter { $0 >= oneYearAgo }
        guard recent.count < 3 else { return false }

        if let lastPrompt = recent.max(), now.timeIntervalSince(lastPrompt) < 30 * 24 * 60 * 60 {
            return false
        }

        return true
    }

    public func recordReviewPrompted(now: Date = Date()) {
        reviewPromptDates.append(now)
        let oneYearAgo = now.addingTimeInterval(-365 * 24 * 60 * 60)
        reviewPromptDates = reviewPromptDates.filter { $0 >= oneYearAgo }
        if let data = try? encoder.encode(reviewPromptDates) {
            defaults.set(data, forKey: Keys.reviewDates)
        }
    }

    /// Shows the subtle iLoveRead card in SessionSummary on every completed break (including Session #1),
    /// so even first-time testers discover the companion app.
    public func shouldShowSummaryPromo(willRequestReview: Bool) -> Bool {
        true
    }
}
