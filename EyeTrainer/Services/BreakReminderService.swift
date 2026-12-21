import Foundation
@preconcurrency import UserNotifications

/// Schedules local eye-break reminders within work hours and handles interactive
/// Lock Screen actions: Start Break, Snooze +10 min, and Snooze +30 min.
@MainActor
public final class BreakReminderService: NSObject, @preconcurrency UNUserNotificationCenterDelegate {
    public static let shared = BreakReminderService()

    // Stable notification identifiers preserved from iLoveEyes for seamless upgrade compatibility.
    public enum Identifiers {
        public static let category = "ILOVEEYES_BREAK_REMINDER"
        public static let actionStartBreak = "ILOVEEYES_ACTION_START_BREAK"
        public static let actionSnooze10 = "ILOVEEYES_ACTION_SNOOZE_10"
        public static let actionSnooze30 = "ILOVEEYES_ACTION_SNOOZE_30"
        public static let scheduledPrefix = "iloveeyes.reminder."
        public static let snoozeID = "iloveeyes.reminder.snooze"
    }

    public var onStartBreakFromNotification: (@MainActor () -> Void)? {
        didSet {
            if hasPendingStartBreak, let handler = onStartBreakFromNotification {
                hasPendingStartBreak = false
                handler()
            }
        }
    }

    private let center: UNUserNotificationCenter
    private var currentLanguage: AppLanguage = .systemDefault
    private var hasPendingStartBreak = false

    public init(center: UNUserNotificationCenter = .current()) {
        self.center = center
        super.init()
    }

    public func registerAsCurrentDelegate() {
        center.delegate = self
    }

    public func configureDelegate(language: AppLanguage) {
        currentLanguage = language
        center.delegate = self
        registerCategories(language: language)
    }

    public func registerCategories(language: AppLanguage) {
        currentLanguage = language
        let startAction = UNNotificationAction(
            identifier: Identifiers.actionStartBreak,
            title: L10n.t(.notifActionStart, lang: language),
            options: [.foreground]
        )
        let snooze10 = UNNotificationAction(
            identifier: Identifiers.actionSnooze10,
            title: L10n.t(.notifActionSnooze10, lang: language),
            options: []
        )
        let snooze30 = UNNotificationAction(
            identifier: Identifiers.actionSnooze30,
            title: L10n.t(.notifActionSnooze30, lang: language),
            options: []
        )

        let category = UNNotificationCategory(
            identifier: Identifiers.category,
            actions: [startAction, snooze10, snooze30],
            intentIdentifiers: [],
            options: []
        )
        center.setNotificationCategories([category])
    }

    public func requestAuthorization() async -> Bool {
        do {
            return try await center.requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }

    public func authorizationStatus() async -> UNAuthorizationStatus {
        let settings = await center.notificationSettings()
        return settings.authorizationStatus
    }

    /// Rebuilds all scheduled local break reminders according to `ReminderSettings`.
    public func syncSchedule(settings: ReminderSettings, language: AppLanguage) async {
        registerCategories(language: language)

        let pending = await center.pendingNotificationRequests()
        let toRemove = pending
            .map(\.identifier)
            .filter { $0.hasPrefix(Identifiers.scheduledPrefix) && $0 != Identifiers.snoozeID }
        if !toRemove.isEmpty {
            center.removePendingNotificationRequests(withIdentifiers: toRemove)
        }

        guard settings.isEnabled else { return }

        let status = await authorizationStatus()
        if status == .notDetermined {
            let granted = await requestAuthorization()
            guard granted else { return }
        } else if status != .authorized && status != .provisional {
            return
        }

        let slots = Self.computeReminderTimes(settings: settings)
        let weekdays = settings.weekdaysOnly ? [2, 3, 4, 5, 6] : [1, 2, 3, 4, 5, 6, 7]

        // Cap total scheduled requests at 56 to leave headroom under iOS's 64-request limit for snoozes.
        let maxTotal = 56
        var count = 0

        for day in weekdays {
            for slot in slots {
                guard count < maxTotal else { return }
                var dateComponents = DateComponents()
                dateComponents.weekday = day
                dateComponents.hour = slot.hour
                dateComponents.minute = slot.minute

                let content = makeNotificationContent(language: language)
                let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
                let id = "\(Identifiers.scheduledPrefix)d\(day).h\(slot.hour).m\(slot.minute)"
                let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
                try? await center.add(request)
                count += 1
            }
        }
    }

    /// Schedules a one-off snooze reminder `minutes` from now.
    public func scheduleSnooze(minutes: Int, language: AppLanguage) async {
        currentLanguage = language
        let status = await authorizationStatus()
        if status == .notDetermined {
            let granted = await requestAuthorization()
            guard granted else { return }
        } else if status != .authorized && status != .provisional {
            return
        }

        let content = makeNotificationContent(language: language, isSnoozed: true)
        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: TimeInterval(max(1, minutes) * 60),
            repeats: false
        )
        let request = UNNotificationRequest(
            identifier: Identifiers.snoozeID,
            content: content,
            trigger: trigger
        )
        center.removePendingNotificationRequests(withIdentifiers: [Identifiers.snoozeID])
        try? await center.add(request)
    }

    /// Pure deterministic helper for unit-testing reminder slot computation.
    public static func computeReminderTimes(settings: ReminderSettings) -> [(hour: Int, minute: Int)] {
        let startMin = max(0, min(23, settings.startHour)) * 60
        let endMin = max(startMin + 15, min(23, settings.endHour) * 60)
        let step = max(15, settings.intervalMinutes)

        var result: [(hour: Int, minute: Int)] = []
        var cursor = startMin + step
        while cursor <= endMin {
            result.append((hour: cursor / 60, minute: cursor % 60))
            cursor += step
        }
        return result
    }

    private func makeNotificationContent(language: AppLanguage, isSnoozed: Bool = false) -> UNMutableNotificationContent {
        let content = UNMutableNotificationContent()
        content.title = isSnoozed
            ? L10n.t(.notifSnoozedTitle, lang: language)
            : L10n.t(.notifTitle, lang: language)
        content.body = L10n.t(.notifBody, lang: language)
        content.sound = .default
        content.categoryIdentifier = Identifiers.category
        return content
    }

    public func handleNotificationAction(_ actionID: String) async {
        switch actionID {
        case Identifiers.actionSnooze10:
            await scheduleSnooze(minutes: 10, language: currentLanguage)
        case Identifiers.actionSnooze30:
            await scheduleSnooze(minutes: 30, language: currentLanguage)
        case Identifiers.actionStartBreak, UNNotificationDefaultActionIdentifier:
            if let handler = onStartBreakFromNotification {
                handler()
            } else {
                hasPendingStartBreak = true
            }
        default:
            break
        }
    }

    // MARK: - UNUserNotificationCenterDelegate
    // Isolated to @MainActor via @preconcurrency conformance so UIKit's synthesized Objective-C
    // completion handlers are always invoked on the main thread (preventing BSDispatchQueueAssertMain SIGABRT).

    public func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }

    public func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        await handleNotificationAction(response.actionIdentifier)
    }
}
