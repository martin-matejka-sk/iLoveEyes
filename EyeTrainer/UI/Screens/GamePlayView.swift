import SwiftUI

public struct GamePlayView: View {
    @Bindable var engine: GameEngine
    let mockService: MockEyeTrackingService?

    @State private var mockHeadTurned = false
    @State private var mockFaceLost = false

    private var lang: AppLanguage { engine.settings.language }

    public var body: some View {
        GeometryReader { geo in
            ZStack {
                splitBackgroundLayer

                // Subtle live deflection indicator dot (helpful in Mock mode)
                if let sample = engine.latestSample, sample.isFaceTracked, shouldShowGazeDot {
                    Circle()
                        .fill((!engine.currentExercise.isStretch && sample.isBlinking) ? Theme.textSecondary.opacity(0.25) : Theme.accent.opacity(0.65))
                        .frame(width: 14, height: 14)
                        .position(
                            x: geo.size.width * (0.5 + engine.liveNormalizedDeflection * 0.45),
                            y: geo.size.height * 0.5
                        )
                        .allowsHitTesting(false)
                }

                // Center phase content
                centerContent

                // Top HUD + optional Diagnostics HUD + optional Mock debug bar
                VStack(spacing: 8) {
                    topHUD
                    Spacer()
                    if engine.settings.showDiagnosticsHUD, let sample = engine.latestSample {
                        diagnosticsHUD(sample)
                    }
                    #if DEBUG
                    if let mockService {
                        mockDebugBar(mockService)
                    }
                    #endif
                }
                .padding(.top, 8)
                .padding(.bottom, 12)
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        guard let mockService else { return }
                        let nx = (value.location.x / max(1, geo.size.width) - 0.5) * 2.2
                        mockService.setTouchGaze(normalizedX: nx)
                    }
                    .onEnded { _ in
                        mockService?.resetGazeToCenter()
                    }
            )
        }
        .preferredColorScheme(.dark)
        .statusBarHidden(true)
        .onAppear {
            mockService?.setSimulatedExercise(engine.currentExercise)
        }
        .onChange(of: engine.currentExercise) { _, newExercise in
            mockService?.setSimulatedExercise(newExercise)
        }
    }

    // MARK: - Split Detection Arrows & Full-Screen Result Backdrop

    private var splitBackgroundLayer: some View {
        let baseBackground: Color = {
            if case .answering = engine.phase {
                return Theme.answeringBackground
            }
            return Theme.background
        }()

        return ZStack {
            baseBackground.ignoresSafeArea()

            // During reading & answering: 50/50 split with huge thick peripheral arrows
            // in soft green whenever the user's gaze is detected on Left (NIE) or Right (ÁNO).
            if isLiveDetectionPhase {
                HStack(spacing: 0) {
                    peripheralArrowHalf(for: .left)
                    peripheralArrowHalf(for: .right)
                }
                .ignoresSafeArea()

                #if DEBUG
                if mockService != nil {
                    Rectangle()
                        .fill(Theme.surfaceElevated.opacity(0.45))
                        .frame(width: 1)
                        .ignoresSafeArea()
                }
                #endif
            }

            // Distinct full-screen result backdrop (no 50/50 split)
            if case .roundResult(_, _, let outcome) = engine.phase {
                fullScreenResultColor(for: outcome)
                    .ignoresSafeArea()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.20), value: engine.phase)
    }

    private func peripheralArrowHalf(for side: GazeSide) -> some View {
        let isDetected = liveDetectedSide == side
        let isHeadWarn = !engine.currentExercise.isStretch && (engine.latestSample?.isHeadTurnedBeyondLimit ?? false)
        let activeColor = isHeadWarn ? Theme.warningAmber : Theme.detectionSoftGreen

        return ZStack {
            Rectangle()
                .fill(isDetected ? activeColor.opacity(0.24) : Color.clear)

            if isDetected {
                Image(systemName: side == .left ? "arrow.left" : "arrow.right")
                    .font(.system(size: 135, weight: .black))
                    .foregroundStyle(activeColor.opacity(0.72))
                    .shadow(color: activeColor.opacity(0.35), radius: 18)
                    .transition(.scale(scale: 0.88).combined(with: .opacity))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .animation(.easeOut(duration: 0.14), value: isDetected)
    }

    private func fullScreenResultColor(for outcome: RoundOutcome) -> Color {
        switch outcome {
        case .hit:
            return Theme.hitGreen.opacity(0.88)
        case .miss:
            return Theme.missYellow.opacity(0.86)
        case .timeout:
            return Theme.surfaceElevated.opacity(0.95)
        }
    }

    // MARK: - Top HUD

    private var topHUD: some View {
        HStack {
            HStack(spacing: 12) {
                Label("\(engine.stats.score)", systemImage: "star.fill")
                    .foregroundStyle(Theme.accent)
                    .monospacedDigit()

                if let total = engine.settings.totalRounds {
                    Text("\(L10n.t(.questionProgress, lang: lang)) \(min(currentRoundDisplay, total))/\(total)")
                        .foregroundStyle(Theme.textSecondary)
                        .monospacedDigit()
                } else {
                    Text("\(L10n.t(.questionProgress, lang: lang)) \(currentRoundDisplay)")
                        .foregroundStyle(Theme.textSecondary)
                        .monospacedDigit()
                }
            }
            .font(.footnote.weight(.semibold))
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Theme.surface.opacity(0.88), in: Capsule())

            Spacer()

            HStack(spacing: 10) {
                Button {
                    if case .paused = engine.phase {
                        engine.resumeFromPause()
                    } else {
                        engine.pauseByUser()
                    }
                } label: {
                    Image(systemName: isPaused ? "play.fill" : "pause.fill")
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(Theme.textPrimary)
                        .frame(width: 36, height: 36)
                        .background(Theme.surface.opacity(0.88), in: Circle())
                }
                .accessibilityLabel(isPaused ? L10n.t(.resume, lang: lang) : L10n.t(.pauseAction, lang: lang))

                Button {
                    engine.finishSessionEarly()
                } label: {
                    Image(systemName: "xmark")
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(Theme.textSecondary)
                        .frame(width: 36, height: 36)
                        .background(Theme.surface.opacity(0.88), in: Circle())
                }
                .accessibilityLabel(L10n.t(.endSessionAction, lang: lang))
            }
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Center Phase Content

    @ViewBuilder
    private var centerContent: some View {
        switch engine.phase {
        case .calibration(let progress):
            VStack(spacing: 18) {
                ZStack {
                    Circle()
                        .stroke(Theme.surfaceElevated, lineWidth: 5)
                        .frame(width: 82, height: 82)
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(Theme.accent, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .frame(width: 82, height: 82)
                    Circle()
                        .fill(Theme.accent)
                        .frame(width: 14, height: 14)
                }

                VStack(spacing: 6) {
                    Text(
                        engine.settings.exerciseMode.isPostureOnlyCalibration
                            ? L10n.t(.calibratePostureTitle, lang: lang)
                            : L10n.t(.calibrateTitle, lang: lang)
                    )
                    .font(.headline)
                    .foregroundStyle(Theme.textPrimary)
                    Text(
                        engine.settings.exerciseMode.isPostureOnlyCalibration
                            ? L10n.t(.calibratePostureSubtitle, lang: lang)
                            : L10n.t(.calibrateSubtitle, lang: lang)
                    )
                    .font(.caption)
                    .foregroundStyle(Theme.textSecondary)
                }
            }

        case .gazeTest(let step):
            gazeTestOverlay(step: step)

        case .exerciseTransition(_, let exercise, let remainingTime):
            ExerciseTransitionOverlay(
                exercise: exercise,
                remainingTime: remainingTime,
                language: lang
            )

        case .reading(_, let question, let remainingTime):
            VStack(spacing: 18) {
                if engine.settings.exerciseMode != .eyes || engine.currentExercise.isStretch {
                    ExerciseTypeBadge(exercise: engine.currentExercise, language: lang)
                        .transition(.scale.combined(with: .opacity))
                }

                questionCard(question: question)

                ZStack {
                    Circle()
                        .stroke(Theme.surfaceElevated, lineWidth: 4)
                        .frame(width: 82, height: 82)
                    Circle()
                        .trim(from: 0, to: max(0, min(1, remainingTime / max(1, engine.settings.readingInterval))))
                        .stroke(Theme.accent, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .frame(width: 82, height: 82)
                    Text("\(max(1, Int(ceil(remainingTime))))")
                        .font(.system(size: 34, weight: .semibold, design: .rounded))
                        .foregroundStyle(Theme.textPrimary)
                        .monospacedDigit()
                }

                HStack(spacing: 36) {
                    sideAnswerPill(side: .left, isActive: liveDetectedSide == .left)
                    sideAnswerPill(side: .right, isActive: liveDetectedSide == .right)
                }

                if engine.needsReturnToCenter {
                    ReturnToCenterBanner(language: lang)
                        .padding(.top, 6)
                } else {
                    Text(engine.currentExercise.isStretch ? engine.currentExercise.movementPrompt(lang: lang) : L10n.t(.readingHint, lang: lang))
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(Theme.textPrimary.opacity(0.90))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 8)
                        .background(Theme.surface.opacity(0.75), in: Capsule())
                        .padding(.horizontal, 24)
                        .padding(.top, 6)
                }
            }

        case .answering(_, let question, let remainingTime, _, let isInGrace, let liveSide, let isHeadWarn):
            VStack(spacing: 18) {
                if engine.settings.exerciseMode != .eyes || engine.currentExercise.isStretch {
                    ExerciseTypeBadge(exercise: engine.currentExercise, language: lang)
                }

                questionCard(question: question)

                HStack(spacing: 36) {
                    sideAnswerPill(side: .left, isActive: liveSide == .left)
                    sideAnswerPill(side: .right, isActive: liveSide == .right)
                }

                if engine.currentExercise.isStretch {
                    StretchHoldRingView(
                        remainingTime: remainingTime,
                        totalWindow: max(engine.currentExercise.minimumAnsweringWindow, engine.settings.answeringInterval),
                        holdProgress: engine.stretchHoldProgress,
                        isHoldingSide: liveSide != nil
                    )
                } else {
                    ZStack {
                        Circle()
                            .stroke(Theme.surfaceElevated, lineWidth: 5)
                            .frame(width: 78, height: 78)
                        Circle()
                            .trim(from: 0, to: max(0, min(1, remainingTime / max(1, engine.settings.answeringInterval))))
                            .stroke(Theme.accent, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                            .frame(width: 78, height: 78)
                        Text("\(max(1, Int(ceil(remainingTime))))")
                            .font(.system(size: 30, weight: .bold, design: .rounded))
                            .foregroundStyle(Theme.textPrimary)
                            .monospacedDigit()
                    }
                }

                if isHeadWarn && !engine.currentExercise.isStretch {
                    Label(L10n.t(.straightenHeadBanner, lang: lang), systemImage: "exclamationmark.triangle.fill")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Theme.warningAmber)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Theme.surface.opacity(0.92), in: Capsule())
                } else if engine.currentExercise.isStretch {
                    Text(liveSide != nil ? L10n.t(.holdStretchPrompt, lang: lang) : engine.currentExercise.movementPrompt(lang: lang))
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(liveSide != nil ? Theme.detectionSoftGreen : Theme.textPrimary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 8)
                        .background(Theme.surface.opacity(0.84), in: Capsule())
                } else {
                    Text(isInGrace ? L10n.t(.lookPrompt, lang: lang) : L10n.t(.holdPrompt, lang: lang))
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(Theme.textPrimary)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 8)
                        .background(Theme.surface.opacity(0.80), in: Capsule())
                }
            }

        case .roundResult(_, let question, let outcome):
            resultBadge(question: question, outcome: outcome)

        case .paused(let reason, _):
            switch reason {
            case .userRequested:
                VStack(spacing: 16) {
                    Image(systemName: "pause.circle")
                        .font(.system(size: 40, weight: .light))
                        .foregroundStyle(Theme.accent)

                    Text(L10n.t(.pausedTitle, lang: lang))
                        .font(.headline)
                        .foregroundStyle(Theme.textPrimary)

                    Button(L10n.t(.resume, lang: lang)) {
                        engine.resumeFromPause()
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.background)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(Theme.accent, in: Capsule())
                }
                .padding(28)
                .background(Theme.surface.opacity(0.95), in: RoundedRectangle(cornerRadius: 22))
                .padding(.horizontal, 32)

            case .headMisaligned(let issue, let recoveryProgress):
                headAlignmentOverlay(issue: issue, recoveryProgress: recoveryProgress)
            }

        case .idle, .sessionSummary:
            EmptyView()
        }
    }

    private func gazeTestOverlay(step: GazeTestStep) -> some View {
        let isLeft = {
            if case .lookLeft = step { return true }
            return false
        }()
        let isRight = {
            if case .lookRight = step { return true }
            return false
        }()
        let isComplete = (step == .complete)
        let progress: Double = {
            switch step {
            case .lookLeft(let p), .lookRight(let p): return p
            case .complete: return 1.0
            }
        }()

        return VStack(spacing: 20) {
            Text(L10n.t(.gazeTestBadge, lang: lang))
                .font(.caption.weight(.bold))
                .foregroundStyle(Theme.accent)
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(Theme.accent.opacity(0.15), in: Capsule())

            HStack(spacing: 20) {
                gazeTestStepPill(
                    label: L10n.t(.no, lang: lang),
                    symbol: "arrow.left",
                    isDone: isRight || isComplete,
                    isActive: isLeft
                )
                gazeTestStepPill(
                    label: L10n.t(.yes, lang: lang),
                    symbol: "arrow.right",
                    isDone: isComplete,
                    isActive: isRight
                )
            }

            ZStack {
                Circle()
                    .stroke(Theme.surfaceElevated, lineWidth: 5)
                    .frame(width: 82, height: 82)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(isComplete ? Theme.hitGreen : Theme.detectionSoftGreen, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .frame(width: 82, height: 82)
                Image(systemName: isComplete ? "checkmark" : (isLeft ? "arrow.left" : "arrow.right"))
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(isComplete ? Theme.hitGreen : Theme.accent)
            }

            VStack(spacing: 6) {
                Text(
                    isComplete
                        ? L10n.t(.gazeTestDone, lang: lang)
                        : (isLeft ? L10n.t(.gazeTestLookLeft, lang: lang) : L10n.t(.gazeTestLookRight, lang: lang))
                )
                .font(.headline)
                .foregroundStyle(Theme.textPrimary)
                .multilineTextAlignment(.center)

                if !isComplete {
                    Text(L10n.t(.tutorialFarFocusCaption, lang: lang))
                        .font(.caption)
                        .foregroundStyle(Theme.textSecondary)
                        .multilineTextAlignment(.center)
                }
            }
            .padding(.horizontal, 12)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(Theme.surface.opacity(0.94), in: RoundedRectangle(cornerRadius: 24))
        .padding(.horizontal, 28)
    }

    private func gazeTestStepPill(label: String, symbol: String, isDone: Bool, isActive: Bool) -> some View {
        HStack(spacing: 6) {
            if isDone {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(Theme.hitGreen)
            } else {
                Image(systemName: symbol)
            }
            Text(label)
                .font(.subheadline.bold())
        }
        .foregroundStyle(isDone ? Theme.hitGreen : (isActive ? Theme.background : Theme.textSecondary))
        .padding(.horizontal, 16)
        .padding(.vertical, 9)
        .background(
            isDone
                ? Theme.hitGreen.opacity(0.16)
                : (isActive ? Theme.accent : Theme.surfaceElevated),
            in: Capsule()
        )
    }

    private func questionCard(question: QuizQuestion) -> some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                Text("L\(question.level)")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(Theme.textSecondary)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2)
                    .background(Theme.surfaceElevated, in: Capsule())

                Text(question.category.uppercased())
                    .font(.caption2.weight(.semibold))
                    .tracking(1.0)
                    .foregroundStyle(Theme.textSecondary.opacity(0.85))
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }

            Text(question.text)
                .font(.system(size: 22, weight: .semibold, design: .rounded))
                .foregroundStyle(Theme.textPrimary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 18)
        .frame(maxWidth: .infinity)
        .background(Theme.surface.opacity(0.92), in: RoundedRectangle(cornerRadius: 20))
        .padding(.horizontal, 24)
    }

    private func sideAnswerPill(side: GazeSide, isActive: Bool) -> some View {
        HStack(spacing: 8) {
            if side == .left {
                Image(systemName: "arrow.left")
            }
            Text(side.answerLabel(lang: lang))
                .font(.headline.bold())
            if side == .right {
                Image(systemName: "arrow.right")
            }
        }
        .foregroundStyle(isActive ? Theme.background : Theme.textPrimary)
        .padding(.horizontal, 22)
        .padding(.vertical, 11)
        .background(
            isActive ? Theme.accent : Theme.surface.opacity(0.85),
            in: Capsule()
        )
    }

    private func resultBadge(question: QuizQuestion, outcome: RoundOutcome) -> some View {
        let correctText = question.correctSide.answerLabel(lang: lang)
        let (icon, title, subtitle, accent): (String, String, String, Color) = {
            switch outcome {
            case .hit:
                return (
                    "checkmark.circle.fill",
                    L10n.t(.pointsPlus1, lang: lang),
                    "\(L10n.t(.correctResult, lang: lang)) (\(correctText))",
                    Theme.hitGreen
                )
            case .miss:
                return (
                    "xmark.circle.fill",
                    L10n.t(.pointsZero, lang: lang),
                    "\(L10n.t(.wrongResult, lang: lang)) \(correctText)",
                    Theme.missYellow
                )
            case .timeout:
                return (
                    "clock.badge.exclamationmark.fill",
                    L10n.t(.pointsZero, lang: lang),
                    "\(engine.currentExercise.timeoutMessage(lang: lang)) \(correctText)",
                    Theme.warningAmber
                )
            }
        }()

        return VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 50))
                .foregroundStyle(accent)

            Text(title)
                .font(.system(size: 36, weight: .heavy, design: .rounded))
                .foregroundStyle(Theme.textPrimary)
                .minimumScaleFactor(0.8)
                .lineLimit(1)

            Text(subtitle)
                .font(.headline)
                .foregroundStyle(Theme.textPrimary.opacity(0.92))
                .multilineTextAlignment(.center)
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)

            if let explanation = question.explanation, !explanation.isEmpty {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "lightbulb.fill")
                        .font(.subheadline)
                        .foregroundStyle(Theme.accent)
                        .padding(.top, 2)
                    Text(explanation)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.accent)
                        .multilineTextAlignment(.leading)
                        .lineLimit(nil)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.surface, in: RoundedRectangle(cornerRadius: 12))
            }

            Text(question.text)
                .font(.caption)
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 2)

            // Clear next-step countdown + tap-to-continue action
            HStack(spacing: 12) {
                Text("\(L10n.t(.nextQuestionIn, lang: lang)) \(max(1, Int(ceil(engine.resultRemainingSeconds)))) s")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Theme.textSecondary)
                    .monospacedDigit()

                Spacer()

                Button {
                    engine.skipResultToNextRound()
                } label: {
                    HStack(spacing: 4) {
                        Text(L10n.t(.continueAction, lang: lang))
                            .font(.caption.weight(.semibold))
                        Image(systemName: "arrow.right")
                            .font(.caption2.weight(.bold))
                    }
                    .foregroundStyle(Theme.accent)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Theme.accent.opacity(0.14), in: Capsule())
                }
                .buttonStyle(.plain)
            }
            .padding(.top, 6)
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 22)
        .frame(maxWidth: .infinity)
        .background(Theme.background.opacity(0.88), in: RoundedRectangle(cornerRadius: 28))
        .padding(.horizontal, 22)
    }

    // MARK: - Head Alignment Guidance Overlay

    private func headAlignmentOverlay(issue: HeadAlignmentIssue, recoveryProgress: Double) -> some View {
        let isRecovering = recoveryProgress > 0
        let accentColor = isRecovering ? Theme.hitGreen : Theme.warningAmber
        let faceX = engine.latestSample?.faceScreenX ?? 0.5
        let faceY = engine.latestSample?.faceScreenY ?? 0.5
        let faceTracked = engine.latestSample?.isFaceTracked ?? false

        return VStack(spacing: 18) {
            ZStack {
                // Target oval representing ideal TrueDepth framing
                Ellipse()
                    .stroke(
                        accentColor.opacity(0.45),
                        style: StrokeStyle(lineWidth: 3, dash: isRecovering ? [] : [8, 6])
                    )
                    .frame(width: 140, height: 185)

                if isRecovering {
                    Ellipse()
                        .trim(from: 0, to: recoveryProgress)
                        .stroke(Theme.hitGreen, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                        .frame(width: 140, height: 185)
                }

                // Crosshair center reference
                Circle()
                    .stroke(Theme.textSecondary.opacity(0.4), lineWidth: 1.5)
                    .frame(width: 18, height: 18)

                // Live face position dot relative to center
                if faceTracked {
                    let dx = max(-55, min(55, (faceX - 0.5) * 160))
                    let dy = max(-75, min(75, (faceY - 0.5) * 200))
                    Circle()
                        .fill(accentColor)
                        .frame(width: 16, height: 16)
                        .offset(x: dx, y: dy)
                        .animation(.easeOut(duration: 0.12), value: dx)
                        .animation(.easeOut(duration: 0.12), value: dy)
                }

                // Directional icon
                Image(systemName: isRecovering ? "checkmark.circle.fill" : issue.symbolName)
                    .font(.system(size: 38))
                    .foregroundStyle(accentColor)
                    .offset(y: -116)
            }
            .padding(.top, 26)

            VStack(spacing: 6) {
                Text(isRecovering ? L10n.t(.holdPosition, lang: lang) : issue.instruction(lang: lang))
                    .font(.headline)
                    .foregroundStyle(Theme.textPrimary)
                    .multilineTextAlignment(.center)

                Text(L10n.t(.headPausedSubtitle, lang: lang))
                    .font(.caption)
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(26)
        .background(Theme.surface.opacity(0.95), in: RoundedRectangle(cornerRadius: 24))
        .padding(.horizontal, 28)
    }

    // MARK: - Optional Sensor Diagnostics HUD

    private func diagnosticsHUD(_ sample: GazeSample) -> some View {
        let zoneText: String = {
            switch sample.zone {
            case .side(.left): return "\(L10n.t(.no, lang: lang)) (←)"
            case .side(.right): return "\(L10n.t(.yes, lang: lang)) (→)"
            case .center: return L10n.t(.center, lang: lang)
            }
        }()

        return VStack(spacing: 6) {
            // Live horizontal gaze bar (-1 left ... +1 right)
            GeometryReader { barGeo in
                ZStack {
                    Capsule()
                        .fill(Theme.surfaceElevated)
                        .frame(height: 6)
                    Rectangle()
                        .fill(Theme.textSecondary.opacity(0.5))
                        .frame(width: 2, height: 10)
                    Circle()
                        .fill(sample.zone == .center ? Theme.textPrimary : Theme.accent)
                        .frame(width: 10, height: 10)
                        .position(
                            x: barGeo.size.width * (0.5 + max(-1, min(1, sample.normalizedX)) * 0.48),
                            y: 6
                        )
                }
            }
            .frame(height: 12)

            HStack(spacing: 12) {
                Text("Zóna: \(zoneText)")
                Text(String(format: "X: %.2f", sample.normalizedX))
                Text(String(format: "Hlava: %.0f°", sample.headDeltaDegrees))
                Text(String(format: "%.0f cm", sample.faceDistanceCm))
            }
            .font(.system(size: 11, weight: .medium, design: .monospaced))
            .foregroundStyle(sample.alignmentIssue == nil ? Theme.textSecondary : Theme.warningAmber)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(Theme.surface.opacity(0.90), in: RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 20)
    }

    // MARK: - Mock Debug Controls

    private func mockDebugBar(_ service: MockEyeTrackingService) -> some View {
        HStack(spacing: 8) {
            Text("MOCK")
                .font(.caption2.bold())
                .foregroundStyle(Theme.accent)

            Button("Žmurk") {
                service.triggerBlink(duration: 0.25)
            }
            .buttonStyle(.bordered)
            .controlSize(.mini)

            Button(mockHeadTurned ? "Hlava: OK" : "Otočiť hlavu") {
                mockHeadTurned.toggle()
                service.setHeadTurned(mockHeadTurned)
            }
            .buttonStyle(.bordered)
            .tint(mockHeadTurned ? Theme.warningAmber : Theme.accent)
            .controlSize(.mini)

            Button(mockFaceLost ? "Vrátiť tvár" : "Strata tváre") {
                mockFaceLost.toggle()
                service.setFaceTracked(!mockFaceLost)
            }
            .buttonStyle(.bordered)
            .tint(mockFaceLost ? Theme.timeoutRed : Theme.accent)
            .controlSize(.mini)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Theme.surface.opacity(0.92), in: Capsule())
    }

    // MARK: - Helpers

    private var isLiveDetectionPhase: Bool {
        switch engine.phase {
        case .gazeTest, .reading, .answering:
            return true
        default:
            return false
        }
    }

    private var liveDetectedSide: GazeSide? {
        guard isLiveDetectionPhase,
              let sample = engine.latestSample,
              sample.isFaceTracked else {
            return nil
        }
        if engine.currentExercise.isStretch {
            return StretchSignalEvaluator.evaluate(
                sample: sample,
                calibration: engine.calibrationProfile,
                exercise: engine.currentExercise
            ).detectedSide
        }
        guard !sample.isBlinking else { return nil }
        if case .side(let side) = sample.zone {
            return side
        }
        return nil
    }

    private var shouldShowGazeDot: Bool {
        switch engine.phase {
        case .gazeTest, .reading, .answering, .calibration:
            return mockService != nil
        default:
            return false
        }
    }

    private var isPaused: Bool {
        if case .paused = engine.phase { return true }
        return false
    }

    private var currentRoundDisplay: Int {
        switch engine.phase {
        case .exerciseTransition(let r, _, _),
             .reading(let r, _, _),
             .answering(let r, _, _, _, _, _, _),
             .roundResult(let r, _, _):
            return r
        default:
            return max(1, engine.stats.roundsCompleted)
        }
    }
}
