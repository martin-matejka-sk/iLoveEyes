import SwiftUI
import UIKit
import XCTest
@testable import EyeTrainer

@MainActor
final class AppStoreScreenshotCaptureTests: XCTestCase {
    private static let localeMap: [(AppLanguage, String)] = [
        (.en, "en-US"),
        (.sk, "sk"),
        (.cs, "cs"),
        (.de, "de-DE"),
        (.es, "es-ES"),
        (.fr, "fr-FR"),
        (.it, "it"),
        (.pl, "pl"),
        (.pt, "pt-BR"),
        (.ja, "ja"),
        (.ko, "ko"),
        (.zhHans, "zh-Hans"),
        (.ar, "ar-SA"),
    ]

    func testCaptureAll13LocaleRawScreenshotsWhenEnabled() throws {
        guard ProcessInfo.processInfo.environment["CAPTURE_APPSTORE_SCREENSHOTS"] == "1" else {
            throw XCTSkip("Set CAPTURE_APPSTORE_SCREENSHOTS=1 to capture App Store raw screenshots.")
        }

        let outRoot = URL(fileURLWithPath: "/tmp/iLoveResetRawScreenshots", isDirectory: true)
        let fm = FileManager.default
        try fm.createDirectory(at: outRoot, withIntermediateDirectories: true)

        // iPhone 6.9" logical size (440 x 956 @ 3x = 1320 x 2868)
        let screenSize = CGSize(width: 440, height: 956)
        let reminderService = BreakReminderService.shared

        for (lang, ascLocale) in Self.localeMap {
            let localeDir = outRoot.appendingPathComponent(ascLocale, isDirectory: true)
            try fm.createDirectory(at: localeDir, withIntermediateDirectories: true)

            let bank = QuestionBank.loadBundled(language: lang, categories: QuizCategory.defaultTriviaSelection)
            let allQuestions = bank.filteredQuestions
            let qEyes = allQuestions.first(where: { QuizCategory.from(localizedName: $0.category) == .science && $0.level == 1 })
                ?? allQuestions[0]
            let qNeck = allQuestions.first(where: { QuizCategory.from(localizedName: $0.category) == .bodyAndMyths })
                ?? allQuestions[min(1, allQuestions.count - 1)]
            let qBack = allQuestions.first(where: { QuizCategory.from(localizedName: $0.category) == .nature })
                ?? allQuestions[min(2, allQuestions.count - 1)]

            let suiteName = "ilovereset.capture.\(ascLocale)"
            let defaults = UserDefaults(suiteName: suiteName)!
            defaults.removePersistentDomain(forName: suiteName)
            let store = ProgressStore(defaults: defaults)
            // Seed 4 breaks today + 5-day workday streak look
            let sampleStats = SessionStats(
                score: 8,
                roundsCompleted: 10,
                hits: 8,
                misses: 2,
                timeouts: 0,
                totalExerciseSeconds: 112
            )
            for _ in 0..<4 {
                store.recordCompletedBreak(stats: sampleStats)
            }

            var settings = GameSettings()
            settings.language = lang
            settings.exerciseMode = .mix
            settings.selectedCategories = QuizCategory.defaultTriviaSelection
            settings.dailyBreakGoal = 5

            let mock = MockEyeTrackingService(settings: settings)
            let engine = GameEngine(
                trackingService: mock,
                feedback: FeedbackController(),
                settings: settings,
                calibrationProfile: .default
            )

            // 01: HomeView (Mix mode, 4/5 daily goal, clean dark UI)
            let homeView = HomeView(
                engine: engine,
                progressStore: store,
                reminderService: reminderService,
                cameraState: .authorized,
                useMockMode: .constant(false),
                isTrueDepthAvailable: true,
                onStart: {},
                onStartLiveTest: {}
            )
            try render(view: homeView, isRTL: lang == .ar, size: screenSize, to: localeDir.appendingPathComponent("01_home.png"))

            // 02: Eyes Mode (Active answering phase with clear question + left/right cues)
            engine.settings.exerciseMode = .eyes
            engine.configureForScreenshotPreview(
                phase: .answering(
                    roundIndex: 2,
                    question: qEyes,
                    remainingTime: 2.4,
                    elapsedTime: 0.6,
                    isInGracePeriod: false,
                    liveDetectedSide: .right,
                    isHeadTurnWarning: false
                ),
                exercise: .eyeGaze,
                stats: SessionStats(score: 2, roundsCompleted: 2, hits: 2, misses: 0, timeouts: 0, totalExerciseSeconds: 26),
                liveNormalizedDeflection: 0.65
            )
            let eyesView = GamePlayView(engine: engine, mockService: nil)
            try render(view: eyesView, isRTL: lang == .ar, size: screenSize, to: localeDir.appendingPathComponent("02_eyes.png"))

            // 03: Neck Stretch Mode (Hold-to-Stretch 74% green ring)
            engine.settings.exerciseMode = .neck
            engine.configureForScreenshotPreview(
                phase: .answering(
                    roundIndex: 4,
                    question: qNeck,
                    remainingTime: 4.8,
                    elapsedTime: 2.2,
                    isInGracePeriod: false,
                    liveDetectedSide: .right,
                    isHeadTurnWarning: false
                ),
                exercise: .neckTilt,
                stretchHoldProgress: 0.74,
                stats: SessionStats(score: 4, roundsCompleted: 4, hits: 4, misses: 0, timeouts: 0, totalExerciseSeconds: 52),
                liveNormalizedDeflection: 0.72
            )
            let neckView = GamePlayView(engine: engine, mockService: nil)
            try render(view: neckView, isRTL: lang == .ar, size: screenSize, to: localeDir.appendingPathComponent("03_neck.png"))

            // 04: Back Side-Bend / Mix Mode (Hold-to-Stretch 66% on left side)
            engine.settings.exerciseMode = .back
            engine.configureForScreenshotPreview(
                phase: .answering(
                    roundIndex: 7,
                    question: qBack,
                    remainingTime: 5.2,
                    elapsedTime: 1.8,
                    isInGracePeriod: false,
                    liveDetectedSide: .left,
                    isHeadTurnWarning: false
                ),
                exercise: .backSideBend,
                stretchHoldProgress: 0.66,
                stats: SessionStats(score: 6, roundsCompleted: 7, hits: 6, misses: 1, timeouts: 0, totalExerciseSeconds: 84),
                liveNormalizedDeflection: -0.68
            )
            let backView = GamePlayView(engine: engine, mockService: nil)
            try render(view: backView, isRTL: lang == .ar, size: screenSize, to: localeDir.appendingPathComponent("04_back.png"))

            // 05: Session Summary (5/5 Daily Goal Met, clean stats)
            let summaryView = SessionSummaryView(
                stats: sampleStats,
                language: lang,
                exerciseMode: .mix,
                breaksToday: 5,
                dailyGoal: 5,
                workdayStreak: 5,
                shouldRequestReview: false,
                showILoveReadPromo: true,
                onReviewRequested: {},
                onPlayAgain: {},
                onReturnHome: {}
            )
            try render(view: summaryView, isRTL: lang == .ar, size: screenSize, to: localeDir.appendingPathComponent("05_summary.png"))

            defaults.removePersistentDomain(forName: suiteName)
        }
    }

    private func render<V: View>(view: V, isRTL: Bool, size: CGSize, to url: URL) throws {
        let wrapped = view
            .environment(\.layoutDirection, isRTL ? .rightToLeft : .leftToRight)
            .preferredColorScheme(.dark)
            .frame(width: size.width, height: size.height)
            .background(Theme.background)

        let controller = UIHostingController(rootView: wrapped)
        controller.overrideUserInterfaceStyle = .dark
        controller.view.backgroundColor = UIColor(Theme.background)

        guard let scene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first else {
            throw NSError(domain: "ScreenshotCapture", code: 2, userInfo: [NSLocalizedDescriptionKey: "No active UIWindowScene"])
        }

        let window = UIWindow(windowScene: scene)
        window.frame = CGRect(origin: .zero, size: size)
        window.overrideUserInterfaceStyle = .dark
        window.rootViewController = controller
        window.makeKeyAndVisible()

        controller.view.frame = window.bounds
        controller.view.setNeedsLayout()
        controller.view.layoutIfNeeded()
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.12))

        let format = UIGraphicsImageRendererFormat()
        format.scale = 3.0
        format.opaque = true
        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        let image = renderer.image { _ in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }
        window.isHidden = true
        window.rootViewController = nil

        guard let data = image.pngData() else {
            throw NSError(domain: "ScreenshotCapture", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed PNG encode for \(url.path)"])
        }
        try data.write(to: url, options: .atomic)
    }
}
