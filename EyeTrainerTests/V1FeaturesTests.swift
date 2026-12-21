import UserNotifications
import XCTest
@testable import EyeTrainer

@MainActor
final class V1FeaturesTests: XCTestCase {

    func testSettingsAndCalibrationPersistInProgressStore() {
        let suiteName = "iloveeyes.tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = ProgressStore(defaults: defaults)
        XCTAssertFalse(store.hasCompletedOnboarding)

        var settings = GameSettings()
        settings.language = .sk
        settings.dailyBreakGoal = 8
        settings.selectedCategories = [.science, .history]
        settings.reminder = ReminderSettings(isEnabled: true, intervalMinutes: 45, startHour: 9, endHour: 17, weekdaysOnly: true)
        store.saveSettings(settings)
        store.markOnboardingCompleted()

        let profile = CalibrationProfile(centerGazeYaw: 0.05, centerHorizontalBlend: -0.02, centerHeadYawDegrees: 1.5, centerHeadPitchDegrees: -2.0)
        store.saveCalibration(profile)

        let reloaded = ProgressStore(defaults: defaults)
        XCTAssertTrue(reloaded.hasCompletedOnboarding)
        XCTAssertEqual(reloaded.loadSettings(), settings)
        XCTAssertEqual(reloaded.loadCalibration(), profile)
    }

    func testWorkdayStreakIgnoresWeekendsWithoutBreaking() {
        let suiteName = "iloveeyes.tests.streak.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!

        // 2026-12-14 is Monday; 2026-12-11 is Friday; 2026-12-10 is Thursday
        let thu = calendar.date(from: DateComponents(year: 2026, month: 12, day: 10, hour: 11))!
        let fri = calendar.date(from: DateComponents(year: 2026, month: 12, day: 11, hour: 15))!
        let mon = calendar.date(from: DateComponents(year: 2026, month: 12, day: 14, hour: 10))!

        let store = ProgressStore(defaults: defaults)
        let stats = SessionStats(score: 6, roundsCompleted: 8, hits: 6, misses: 2, timeouts: 0, totalExerciseSeconds: 95)

        store.recordCompletedBreak(stats: stats, date: thu)
        store.recordCompletedBreak(stats: stats, date: fri)
        store.recordCompletedBreak(stats: stats, date: mon)

        // Skipping Saturday & Sunday must preserve the 3-workday streak!
        XCTAssertEqual(store.workdayStreak(now: mon, calendar: calendar), 3)
        XCTAssertEqual(store.breaksToday(now: mon, calendar: calendar), 1)
    }

    func testSmartReviewAndPromoCoexistWithoutCollision() {
        let suiteName = "iloveeyes.tests.review.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = ProgressStore(defaults: defaults)
        let goodStats = SessionStats(score: 7, roundsCompleted: 8, hits: 7, misses: 1, timeouts: 0, totalExerciseSeconds: 110)

        // Session 1: never request review, but DO show subtle iLoveRead card for first-time users
        store.recordCompletedBreak(stats: goodStats)
        XCTAssertFalse(store.shouldRequestReview(stats: goodStats, hadTrackingError: false))
        XCTAssertTrue(store.shouldShowSummaryPromo(willRequestReview: false))

        // Session 2 with tracking error: never request review, still show subtle promo
        store.recordCompletedBreak(stats: goodStats)
        XCTAssertFalse(store.shouldRequestReview(stats: goodStats, hadTrackingError: true))

        // Session 2 clean: request review AND keep subtle summary promo visible
        let shouldReview = store.shouldRequestReview(stats: goodStats, hadTrackingError: false)
        XCTAssertTrue(shouldReview)
        XCTAssertTrue(store.shouldShowSummaryPromo(willRequestReview: shouldReview))

        // Once review is recorded, next session suppresses review (30-day cooldown) and allows subtle iLoveRead promo
        store.recordReviewPrompted()
        store.recordCompletedBreak(stats: goodStats)
        let shouldReviewNext = store.shouldRequestReview(stats: goodStats, hadTrackingError: false)
        XCTAssertFalse(shouldReviewNext)
        XCTAssertTrue(store.shouldShowSummaryPromo(willRequestReview: shouldReviewNext))
    }

    func testQuestionBankCategoryFilteringExcludesMathByDefault() {
        let skBank = QuestionBank.loadBundled(
            language: .sk,
            categories: QuizCategory.defaultTriviaSelection
        )
        XCTAssertGreaterThan(skBank.filteredQuestions.count, 700)

        for _ in 0..<50 {
            let q = skBank.nextQuestion(level: 1)
            XCTAssertNotEqual(QuizCategory.from(localizedName: q.category), .math)
        }
    }

    func testReminderSlotComputationRespectsWorkWindowAndInterval() {
        let settings = ReminderSettings(
            isEnabled: true,
            intervalMinutes: 60,
            startHour: 9,
            endHour: 17,
            weekdaysOnly: true
        )
        let slots = BreakReminderService.computeReminderTimes(settings: settings)
        XCTAssertEqual(slots.count, 8) // 10:00 through 17:00
        XCTAssertEqual(slots.first?.hour, 10)
        XCTAssertEqual(slots.last?.hour, 17)
    }

    func testFiveSecondLiveGazeTestAdvancesLeftRightCompleteThenStartsQuiz() {
        let tracker = NoOpEyeTracker()
        let feedback = NoOpFeedback()
        let q = QuizQuestion(id: 99, text: "Test?", answer: true, category: "Science", level: 1)
        let engine = GameEngine(
            trackingService: tracker,
            feedback: feedback,
            settings: GameSettings(),
            questionProvider: { q }
        )

        engine.startSession(skipCalibration: true, includeGazeTest: true)
        guard case .gazeTest(.lookLeft) = engine.phase else {
            return XCTFail("Expected .gazeTest(.lookLeft), got \(engine.phase)")
        }

        var t: TimeInterval = 0
        // Initial frame + hold far left for 0.6s -> advances to .lookRight
        for _ in 0..<7 {
            t += 0.1
            engine.process(sample: GazeSample(timestamp: t, isFaceTracked: true, isBlinking: false, normalizedX: -0.9, zone: .side(.left), headDeltaDegrees: 0, isHeadTurnedBeyondLimit: false))
        }
        guard case .gazeTest(.lookRight) = engine.phase else {
            return XCTFail("Expected .gazeTest(.lookRight), got \(engine.phase)")
        }

        // Hold far right for 0.6s -> advances to .complete
        for _ in 0..<7 {
            t += 0.1
            engine.process(sample: GazeSample(timestamp: t, isFaceTracked: true, isBlinking: false, normalizedX: 0.9, zone: .side(.right), headDeltaDegrees: 0, isHeadTurnedBeyondLimit: false))
        }
        XCTAssertEqual(engine.phase, .gazeTest(step: .complete))

        // After 0.8s celebration -> automatically starts round 1 reading
        for _ in 0..<8 {
            t += 0.1
            engine.process(sample: GazeSample(timestamp: t, isFaceTracked: true, isBlinking: false, normalizedX: 0, zone: .center, headDeltaDegrees: 0, isHeadTurnedBeyondLimit: false))
        }
        if case .reading(let roundIndex, _, _) = engine.phase {
            XCTAssertEqual(roundIndex, 1)
        } else {
            XCTFail("Expected .reading(roundIndex: 1), got \(engine.phase)")
        }
    }

    func testNotificationTapInvokesCompletionOnMainThreadAndBuffersColdLaunchAction() async {
        let service = BreakReminderService()

        // 1. Cold-launch buffering: tap arrives before AppCoordinator attaches callback
        await service.handleNotificationAction(UNNotificationDefaultActionIdentifier)
        var startTriggeredCount = 0
        service.onStartBreakFromNotification = {
            startTriggeredCount += 1
        }
        XCTAssertEqual(startTriggeredCount, 1)

        // 2. Subsequent notification tap triggers immediately
        await service.handleNotificationAction(BreakReminderService.Identifiers.actionStartBreak)
        XCTAssertEqual(startTriggeredCount, 2)

        // 3. Verify synthesized ObjC delegate completionHandler runs strictly on MainThread
        let sel = NSSelectorFromString("userNotificationCenter:willPresentNotification:withCompletionHandler:")
        guard let method = class_getInstanceMethod(BreakReminderService.self, sel) else {
            return XCTFail("Missing ObjC selector \(sel)")
        }
        typealias WillPresentIMP = @convention(c) (
            AnyObject,
            Selector,
            AnyObject?,
            AnyObject?,
            @escaping @convention(block) (UInt) -> Void
        ) -> Void
        let imp = unsafeBitCast(method_getImplementation(method), to: WillPresentIMP.self)

        let ranOnMain = await withCheckedContinuation { (cont: CheckedContinuation<Bool, Never>) in
            imp(service, sel, nil, nil) { _ in
                cont.resume(returning: Thread.isMainThread)
            }
        }
        XCTAssertTrue(ranOnMain, "UNUserNotificationCenterDelegate completionHandler must execute on MainThread")
    }

    func testILoveResetBrandingSummaryLabelsAndLegacyUserDefaultsCompatibility() throws {
        // 1. Display name in app host bundle must be iLoveReset while Bundle ID stays unchanged
        XCTAssertEqual(Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String, "iLoveReset")
        XCTAssertEqual(Bundle.main.bundleIdentifier, "sk.matejka.iloveeyes.app")

        // 2. All 13 localizations use iLoveReset and clean summary labels without (+1)/(0)
        for lang in AppLanguage.allCases {
            let disclaimer = L10n.t(.disclaimerText, lang: lang)
            let hwBody = L10n.t(.trueDepthRequiredBody, lang: lang)
            XCTAssertTrue(disclaimer.contains("iLoveReset"), "Missing iLoveReset in disclaimer for \(lang)")
            XCTAssertFalse(disclaimer.contains("iLoveEyes"), "Stale iLoveEyes in disclaimer for \(lang)")
            XCTAssertTrue(hwBody.contains("iLoveReset"), "Missing iLoveReset in trueDepthRequiredBody for \(lang)")
            XCTAssertFalse(hwBody.contains("iLoveEyes"), "Stale iLoveEyes in trueDepthRequiredBody for \(lang)")

            XCTAssertFalse(L10n.t(.hitsLabel, lang: lang).contains("(+1)"), "Unexpected (+1) in hitsLabel for \(lang)")
            XCTAssertFalse(L10n.t(.missesLabel, lang: lang).contains("(0)"), "Unexpected (0) in missesLabel for \(lang)")
            XCTAssertFalse(L10n.t(.timeoutsLabel, lang: lang).contains("(0)"), "Unexpected (0) in timeoutsLabel for \(lang)")
        }

        // 3. Dynamic break duration reflects round count & endless mode
        var shortSettings = GameSettings()
        shortSettings.totalRounds = 5
        shortSettings.readingInterval = 4.0
        shortSettings.answeringInterval = 3.0
        XCTAssertEqual(shortSettings.estimatedDurationLabel, "~1 min")

        shortSettings.totalRounds = nil
        XCTAssertEqual(shortSettings.estimatedDurationLabel, "∞")

        // 4. Legacy UserDefaults keys load seamlessly into ProgressStore
        let suiteName = "iloveeyes.tests.legacy.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        defaults.set(true, forKey: "iloveeyes.onboardingDone.v1")
        let legacyRecord = [CompletedBreakRecord(roundsCompleted: 8, hits: 7, durationSeconds: 120)]
        defaults.set(try JSONEncoder().encode(legacyRecord), forKey: "iloveeyes.breakHistory.v1")

        let store = ProgressStore(defaults: defaults)
        XCTAssertTrue(store.hasCompletedOnboarding)
        XCTAssertEqual(store.totalCompletedSessions, 1)
    }
}

private final class NoOpEyeTracker: EyeTrackingProviding, @unchecked Sendable {
    var isRealTrueDepth: Bool { false }
    func makeSampleStream() -> AsyncStream<GazeSample> { AsyncStream { _ in } }
    func start() async {}
    func stop() async {}
    func updateCalibration(_ profile: CalibrationProfile) async {}
    func updateHeadBaseline(yawDegrees: Double, pitchDegrees: Double) async {}
    func updateSettings(_ settings: GameSettings) async {}
}

@MainActor
private final class NoOpFeedback: FeedbackProviding {
    func updateSettings(_ settings: GameSettings) {}
    func trigger(_ event: FeedbackEvent) {}
}
