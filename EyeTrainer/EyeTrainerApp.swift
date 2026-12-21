import SwiftUI
import UIKit
import UserNotifications

final class EyeTrainerAppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        BreakReminderService.shared.registerAsCurrentDelegate()
        return true
    }

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        BreakReminderService.shared.registerAsCurrentDelegate()
        return true
    }
}

@main
struct EyeTrainerApp: App {
    @UIApplicationDelegateAdaptor(EyeTrainerAppDelegate.self) private var appDelegate
    @State private var coordinator = AppCoordinator()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            RootView(coordinator: coordinator)
                .preferredColorScheme(.dark)
                .onChange(of: scenePhase) { _, newPhase in
                    if newPhase == .active {
                        coordinator.handleSceneBecameActive()
                    }
                }
        }
    }
}

@MainActor
@Observable
final class AppCoordinator {
    let isTrueDepthAvailable: Bool
    let progressStore: ProgressStore
    let cameraPermission: CameraPermissionManager
    let reminderService: BreakReminderService

    var useMockMode: Bool {
        didSet {
            rebuildTrackingService()
        }
    }

    var shouldPromptReviewForLatestSummary: Bool = false
    var shouldShowILoveReadPromoForLatestSummary: Bool = false

    let engine: GameEngine
    private(set) var activeMockService: MockEyeTrackingService?
    private var pendingStartFromNotification: Bool = false

    init(reminderService: BreakReminderService = .shared) {
        let supported = ARKitEyeTrackingService.isSupported
        self.isTrueDepthAvailable = supported
        let store = ProgressStore()
        self.progressStore = store
        self.cameraPermission = CameraPermissionManager()
        self.reminderService = reminderService

        let savedSettings = store.loadSettings()
        let savedCalibration = store.loadCalibration()

        #if DEBUG
        let initialMock = !supported
        #else
        let initialMock = false
        #endif
        self.useMockMode = initialMock

        let feedback = FeedbackController()
        let tracker: any EyeTrackingProviding
        if initialMock {
            let mock = MockEyeTrackingService(settings: savedSettings)
            self.activeMockService = mock
            tracker = mock
        } else {
            self.activeMockService = nil
            tracker = ARKitEyeTrackingService(calibration: savedCalibration, settings: savedSettings)
        }

        self.engine = GameEngine(
            trackingService: tracker,
            feedback: feedback,
            settings: savedSettings,
            calibrationProfile: savedCalibration
        )

        wireCallbacks()
    }

    private func wireCallbacks() {
        engine.onSettingsChanged = { [weak self] updated in
            guard let self else { return }
            self.progressStore.saveSettings(updated)
            Task {
                await self.reminderService.syncSchedule(
                    settings: updated.reminder,
                    language: updated.language
                )
            }
        }

        engine.onCalibrationSaved = { [weak self] profile in
            self?.progressStore.saveCalibration(profile)
        }

        engine.onSessionCompleted = { [weak self] stats, hadTrackingIssue in
            guard let self else { return }
            self.progressStore.recordCompletedBreak(stats: stats)
            let canReview = self.progressStore.shouldRequestReview(
                stats: stats,
                hadTrackingError: hadTrackingIssue
            )
            self.shouldPromptReviewForLatestSummary = canReview
            self.shouldShowILoveReadPromoForLatestSummary = self.progressStore.shouldShowSummaryPromo(
                willRequestReview: canReview
            )
        }

        reminderService.configureDelegate(language: engine.settings.language)
        reminderService.onStartBreakFromNotification = { [weak self] in
            guard let self else { return }
            self.handleStartBreakFromNotification()
        }
    }

    func handleSceneBecameActive() {
        cameraPermission.refresh()
        if pendingStartFromNotification {
            pendingStartFromNotification = false
            startBreakIfIdleOrSummary()
        }
    }

    private func handleStartBreakFromNotification() {
        guard progressStore.hasCompletedOnboarding else { return }
        if UIApplication.shared.applicationState == .active {
            pendingStartFromNotification = false
            startBreakIfIdleOrSummary()
        } else {
            // Defer ARSession / camera startup until the scene reaches .active foreground state.
            pendingStartFromNotification = true
        }
    }

    private func startBreakIfIdleOrSummary() {
        guard progressStore.hasCompletedOnboarding else { return }
        switch engine.phase {
        case .idle, .sessionSummary:
            startSessionWithPermissionCheck()
        default:
            break
        }
    }

    func completeOnboardingAndStart() async {
        if useMockMode {
            progressStore.markOnboardingCompleted()
            startSession(includeGazeTest: true)
            return
        }

        let granted = await cameraPermission.requestAccess()
        if granted {
            progressStore.markOnboardingCompleted()
            startSession(includeGazeTest: true)
        }
    }

    func skipOnboardingToHome() {
        progressStore.markOnboardingCompleted()
    }

    func startSessionWithPermissionCheck(includeGazeTest: Bool = false) {
        if useMockMode {
            startSession(includeGazeTest: includeGazeTest)
            return
        }

        cameraPermission.refresh()
        switch cameraPermission.state {
        case .authorized:
            startSession(includeGazeTest: includeGazeTest)
        case .notDetermined:
            Task {
                let granted = await cameraPermission.requestAccess()
                if granted {
                    self.startSession(includeGazeTest: includeGazeTest)
                }
            }
        case .deniedOrRestricted:
            // HomeView displays a calm guidance card with Open iOS Settings button.
            break
        }
    }

    func startSession(includeGazeTest: Bool = false) {
        shouldPromptReviewForLatestSummary = false
        shouldShowILoveReadPromoForLatestSummary = false
        engine.startSession(skipCalibration: false, includeGazeTest: includeGazeTest)
    }

    func markReviewRequested() {
        shouldPromptReviewForLatestSummary = false
        progressStore.recordReviewPrompted()
    }

    private func rebuildTrackingService() {
        #if DEBUG
        if useMockMode || !isTrueDepthAvailable {
            let mock = MockEyeTrackingService(settings: engine.settings)
            activeMockService = mock
            engine.replaceTrackingService(mock)
            return
        }
        #endif
        activeMockService = nil
        engine.replaceTrackingService(
            ARKitEyeTrackingService(
                calibration: engine.calibrationProfile,
                settings: engine.settings
            )
        )
    }
}

struct RootView: View {
    @Bindable var coordinator: AppCoordinator

    var body: some View {
        #if !DEBUG
        if !coordinator.isTrueDepthAvailable {
            UnsupportedDeviceView(language: coordinator.engine.settings.language)
        } else {
            mainFlow
        }
        #else
        mainFlow
        #endif
    }

    @ViewBuilder
    private var mainFlow: some View {
        if !coordinator.progressStore.hasCompletedOnboarding {
            OnboardingView(
                language: Binding(
                    get: { coordinator.engine.settings.language },
                    set: { coordinator.engine.settings.language = $0 }
                ),
                cameraState: coordinator.cameraPermission.state,
                isTrueDepthAvailable: coordinator.isTrueDepthAvailable,
                onAllowAndStart: { await coordinator.completeOnboardingAndStart() },
                onSkipToHome: { coordinator.skipOnboardingToHome() }
            )
        } else {
            switch coordinator.engine.phase {
            case .idle:
                HomeView(
                    engine: coordinator.engine,
                    progressStore: coordinator.progressStore,
                    reminderService: coordinator.reminderService,
                    cameraState: coordinator.cameraPermission.state,
                    useMockMode: $coordinator.useMockMode,
                    isTrueDepthAvailable: coordinator.isTrueDepthAvailable,
                    onStart: { coordinator.startSessionWithPermissionCheck() },
                    onStartLiveTest: { coordinator.startSessionWithPermissionCheck(includeGazeTest: true) }
                )

            case .sessionSummary(let stats):
                SessionSummaryView(
                    stats: stats,
                    language: coordinator.engine.settings.language,
                    exerciseMode: coordinator.engine.settings.exerciseMode,
                    breaksToday: coordinator.progressStore.breaksToday(),
                    dailyGoal: coordinator.engine.settings.dailyBreakGoal,
                    workdayStreak: coordinator.progressStore.workdayStreak(),
                    shouldRequestReview: coordinator.shouldPromptReviewForLatestSummary,
                    showILoveReadPromo: coordinator.shouldShowILoveReadPromoForLatestSummary,
                    onReviewRequested: { coordinator.markReviewRequested() },
                    onPlayAgain: { coordinator.startSessionWithPermissionCheck() },
                    onReturnHome: { coordinator.engine.stopSession() }
                )

            default:
                GamePlayView(
                    engine: coordinator.engine,
                    mockService: coordinator.activeMockService
                )
            }
        }
    }
}
