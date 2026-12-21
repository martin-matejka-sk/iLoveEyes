import SwiftUI

/// Smooth 4-second looping SwiftUI vector animation illustrating the core eye-health mechanic:
/// Focus FAR PAST the phone edge (2+ meters away) to relax eye focusing muscles —
/// Left = NO, back to center, Right = YES.
public struct GazeTutorialAnimationView: View {
    public let language: AppLanguage
    public let compact: Bool

    public init(language: AppLanguage, compact: Bool = false) {
        self.language = language
        self.compact = compact
    }

    public var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { timeline in
            let cycle = timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 4.0) / 4.0
            let state = animationState(for: cycle)

            VStack(spacing: compact ? 8 : 12) {
                ZStack {
                    // Subtle far-distance horizon arc (2+ m behind the phone)
                    Ellipse()
                        .stroke(
                            Theme.accent.opacity(0.16),
                            style: StrokeStyle(lineWidth: 1, dash: [4, 5])
                        )
                        .frame(width: compact ? 250 : 284, height: compact ? 64 : 74)
                        .offset(y: compact ? -22 : -26)

                    Text(L10n.t(.tutorialDistanceLabel, lang: language))
                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                        .foregroundStyle(Theme.accent.opacity(0.85))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Theme.surfaceElevated.opacity(0.9), in: Capsule())
                        .offset(y: compact ? -54 : -62)

                    // Gaze beam sweeping FAR past the phone edges
                    GazeBeamShape(gazeX: state.gazeX)
                        .fill(
                            LinearGradient(
                                colors: [
                                    state.beamColor.opacity(0.55),
                                    state.beamColor.opacity(0.06)
                                ],
                                startPoint: .bottom,
                                endPoint: .top
                            )
                        )
                        .frame(width: compact ? 260 : 296, height: compact ? 104 : 118)
                        .offset(y: compact ? -4 : -6)

                    // Left (NO) & Right (YES) far-side targets outside the phone
                    HStack {
                        farSidePill(
                            label: L10n.t(.no, lang: language),
                            symbol: "arrow.left",
                            isActive: state.activeSide == .left
                        )
                        Spacer()
                        farSidePill(
                            label: L10n.t(.yes, lang: language),
                            symbol: "arrow.right",
                            isActive: state.activeSide == .right
                        )
                    }
                    .padding(.horizontal, compact ? 4 : 6)
                    .offset(y: compact ? -14 : -16)

                    // Mini phone in center
                    VStack(spacing: 3) {
                        Capsule()
                            .fill(Theme.textSecondary.opacity(0.45))
                            .frame(width: 18, height: 2.5)
                        Text("?")
                            .font(.system(size: compact ? 16 : 18, weight: .bold, design: .rounded))
                            .foregroundStyle(Theme.accent)
                    }
                    .frame(width: compact ? 46 : 52, height: compact ? 68 : 76)
                    .background(Theme.surfaceElevated, in: RoundedRectangle(cornerRadius: 12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Theme.accent.opacity(0.5), lineWidth: 1.2)
                    )
                    .offset(y: compact ? -4 : -6)

                    // Stylized pair of eyes at bottom looking far past the phone
                    HStack(spacing: 14) {
                        eyeGraphic(pupilOffsetX: state.gazeX * 5.5)
                        eyeGraphic(pupilOffsetX: state.gazeX * 5.5)
                    }
                    .offset(y: compact ? 44 : 50)
                }
                .frame(height: compact ? 128 : 144)

                Text(L10n.t(.tutorialFarFocusCaption, lang: language))
                    .font(.caption)
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 8)
            }
            .padding(.vertical, compact ? 12 : 14)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: 20))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Theme.accent.opacity(0.22), lineWidth: 1)
            )
        }
    }

    private struct AnimState {
        let gazeX: Double      // -1.0 (far left) ... 0.0 (center) ... +1.0 (far right)
        let activeSide: GazeSide?
        var beamColor: Color {
            activeSide == nil ? Theme.accent : Theme.detectionSoftGreen
        }
    }

    /// 4-second timeline:
    /// 0.00–0.12: Center
    /// 0.12–0.22: Sweep to far left
    /// 0.22–0.44: Hold far left (NO lights up)
    /// 0.44–0.54: Return to center
    /// 0.54–0.64: Sweep to far right
    /// 0.64–0.86: Hold far right (YES lights up)
    /// 0.86–1.00: Return to center
    private func animationState(for t: Double) -> AnimState {
        switch t {
        case 0.00..<0.12:
            return AnimState(gazeX: 0, activeSide: nil)
        case 0.12..<0.22:
            let p = smoothstep((t - 0.12) / 0.10)
            return AnimState(gazeX: -p, activeSide: p > 0.65 ? .left : nil)
        case 0.22..<0.44:
            return AnimState(gazeX: -1.0, activeSide: .left)
        case 0.44..<0.54:
            let p = smoothstep((t - 0.44) / 0.10)
            return AnimState(gazeX: -(1.0 - p), activeSide: p < 0.35 ? .left : nil)
        case 0.54..<0.64:
            let p = smoothstep((t - 0.54) / 0.10)
            return AnimState(gazeX: p, activeSide: p > 0.65 ? .right : nil)
        case 0.64..<0.86:
            return AnimState(gazeX: 1.0, activeSide: .right)
        default:
            let p = smoothstep((t - 0.86) / 0.14)
            return AnimState(gazeX: 1.0 - p, activeSide: p < 0.35 ? .right : nil)
        }
    }

    private func smoothstep(_ x: Double) -> Double {
        let clamped = max(0, min(1, x))
        return clamped * clamped * (3 - 2 * clamped)
    }

    private func farSidePill(label: String, symbol: String, isActive: Bool) -> some View {
        HStack(spacing: 4) {
            if symbol == "arrow.left" {
                Image(systemName: symbol)
                    .font(.caption2.bold())
            }
            Text(label)
                .font(.caption.bold())
            if symbol == "arrow.right" {
                Image(systemName: symbol)
                    .font(.caption2.bold())
            }
        }
        .foregroundStyle(isActive ? Theme.background : Theme.textSecondary)
        .padding(.horizontal, 11)
        .padding(.vertical, 8)
        .background(
            isActive ? Theme.detectionSoftGreen : Theme.surfaceElevated,
            in: Capsule()
        )
        .scaleEffect(isActive ? 1.08 : 1.0)
        .shadow(color: isActive ? Theme.detectionSoftGreen.opacity(0.45) : .clear, radius: 10)
        .animation(.easeOut(duration: 0.15), value: isActive)
    }

    private func eyeGraphic(pupilOffsetX: Double) -> some View {
        ZStack {
            Capsule()
                .fill(Theme.surfaceElevated)
                .frame(width: 28, height: 15)
                .overlay(
                    Capsule()
                        .stroke(Theme.accent.opacity(0.6), lineWidth: 1.2)
                )
            Circle()
                .fill(Theme.accent)
                .frame(width: 8, height: 8)
                .offset(x: pupilOffsetX)
        }
    }
}

/// Cone-shaped gaze ray emanating from the eyes at the bottom and reaching far past
/// the left or right edge of the phone at the top.
private struct GazeBeamShape: Shape {
    var gazeX: Double

    var animatableData: Double {
        get { gazeX }
        set { gazeX = newValue }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let originLeft = CGPoint(x: rect.midX - 10, y: rect.maxY - 6)
        let originRight = CGPoint(x: rect.midX + 10, y: rect.maxY - 6)

        let targetX = rect.midX + gazeX * (rect.width * 0.44)
        let spread: CGFloat = 24
        let topLeft = CGPoint(x: targetX - spread, y: rect.minY + 4)
        let topRight = CGPoint(x: targetX + spread, y: rect.minY + 4)

        path.move(to: originLeft)
        path.addLine(to: topLeft)
        path.addLine(to: topRight)
        path.addLine(to: originRight)
        path.closeSubpath()
        return path
    }
}

/// Modal help sheet accessible from the "?" button on HomeView (covers Eyes, Neck, and Back).
public struct GazeTutorialSheet: View {
    public let language: AppLanguage
    public let initialMode: ExerciseMode
    public let onStartLiveTest: () -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var selectedTab: ExerciseMode

    public init(
        language: AppLanguage,
        initialMode: ExerciseMode = .eyes,
        onStartLiveTest: @escaping () -> Void
    ) {
        self.language = language
        self.initialMode = initialMode
        self.onStartLiveTest = onStartLiveTest
        let defaultTab: ExerciseMode = (initialMode == .neck || initialMode == .back) ? initialMode : .eyes
        self._selectedTab = State(initialValue: defaultTab)
    }

    private let tutorialTabs: [ExerciseMode] = [.eyes, .neck, .back]

    public var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()

                VStack(spacing: 16) {
                    Picker("", selection: $selectedTab) {
                        ForEach(tutorialTabs) { tab in
                            Text(tab.label(lang: language)).tag(tab)
                        }
                    }
                    .pickerStyle(.segmented)

                    switch selectedTab {
                    case .neck:
                        StretchTutorialAnimationView(target: .neck, language: language)
                    case .back:
                        StretchTutorialAnimationView(target: .back, language: language)
                    default:
                        GazeTutorialAnimationView(language: language, compact: false)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text(L10n.t(.howToPlay, lang: language))
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(Theme.accent)

                        if selectedTab == .eyes {
                            tipRow(icon: "eye.fill", text: L10n.t(.tutorialTipDistance, lang: language))
                        } else if selectedTab == .back {
                            tipRow(icon: "iphone.gen3", text: L10n.t(.modeStationaryPhoneTip, lang: language))
                        }
                        tipRow(icon: "arrow.left.and.right", text: selectedTab.rule2Text(lang: language))
                        tipRow(icon: "lock.shield.fill", text: L10n.t(.privacyBadgeShort, lang: language))
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.surface, in: RoundedRectangle(cornerRadius: 16))

                    Spacer()

                    if selectedTab == .eyes {
                        Button {
                            dismiss()
                            onStartLiveTest()
                        } label: {
                            Label(L10n.t(.try5sGazeTest, lang: language), systemImage: "scope")
                                .font(.headline)
                                .foregroundStyle(Theme.background)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(Theme.accent, in: RoundedRectangle(cornerRadius: 16))
                        }
                    }
                }
                .padding(20)
            }
            .navigationTitle(L10n.t(.howToPlay, lang: language))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(L10n.t(.done, lang: language)) { dismiss() }
                        .foregroundStyle(Theme.accent)
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func tipRow(icon: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(Theme.accent)
                .frame(width: 18, height: 18)
            Text(text)
                .font(.caption)
                .foregroundStyle(Theme.textPrimary.opacity(0.92))
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
