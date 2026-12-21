import SwiftUI

/// Compact pill identifying the active round's physical movement (Eyes / Neck Tilt / Neck Turn / Back Bend).
public struct ExerciseTypeBadge: View {
    let exercise: RoundExerciseType
    let language: AppLanguage

    public init(exercise: RoundExerciseType, language: AppLanguage) {
        self.exercise = exercise
        self.language = language
    }

    public var body: some View {
        HStack(spacing: 7) {
            Image(systemName: exercise.symbolName)
                .font(.caption.weight(.bold))
            Text(exercise.badgeTitle(lang: language))
                .font(.caption.weight(.bold))
                .tracking(0.6)
        }
        .foregroundStyle(exercise.isStretch ? Theme.hitGreen : Theme.accent)
        .padding(.horizontal, 14)
        .padding(.vertical, 7)
        .background(
            (exercise.isStretch ? Theme.hitGreen : Theme.accent).opacity(0.16),
            in: Capsule()
        )
        .overlay(
            Capsule()
                .stroke((exercise.isStretch ? Theme.hitGreen : Theme.accent).opacity(0.35), lineWidth: 1)
        )
    }
}

/// Dual-ring circular indicator for Hold-to-Stretch rounds:
/// outer ring fills smoothly (`0 -> 1`) during the 2-second hold while the center shows remaining seconds.
public struct StretchHoldRingView: View {
    let remainingTime: TimeInterval
    let totalWindow: TimeInterval
    let holdProgress: Double
    let isHoldingSide: Bool

    public init(
        remainingTime: TimeInterval,
        totalWindow: TimeInterval,
        holdProgress: Double,
        isHoldingSide: Bool
    ) {
        self.remainingTime = remainingTime
        self.totalWindow = totalWindow
        self.holdProgress = holdProgress
        self.isHoldingSide = isHoldingSide
    }

    public var body: some View {
        ZStack {
            // Subtle time-window ring
            Circle()
                .stroke(Theme.surfaceElevated, lineWidth: 4)
                .frame(width: 84, height: 84)
            Circle()
                .trim(from: 0, to: max(0, min(1, remainingTime / max(1, totalWindow))))
                .stroke(Theme.accent.opacity(0.45), style: StrokeStyle(lineWidth: 4, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .frame(width: 84, height: 84)

            // Prominent green Hold-to-Stretch progress ring
            Circle()
                .trim(from: 0, to: max(0, min(1, holdProgress)))
                .stroke(
                    Theme.detectionSoftGreen,
                    style: StrokeStyle(lineWidth: 7, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .frame(width: 84, height: 84)
                .animation(.easeOut(duration: 0.10), value: holdProgress)

            if holdProgress >= 0.99 {
                Image(systemName: "checkmark")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(Theme.hitGreen)
            } else {
                Text("\(max(1, Int(ceil(remainingTime))))")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(isHoldingSide ? Theme.detectionSoftGreen : Theme.textPrimary)
                    .monospacedDigit()
            }
        }
    }
}

/// Gentle reminder banner shown during `reading` after a stretch round until the user returns upright to center.
public struct ReturnToCenterBanner: View {
    let language: AppLanguage

    public init(language: AppLanguage) {
        self.language = language
    }

    public var body: some View {
        Label(L10n.t(.returnToCenterHint, lang: language), systemImage: "arrow.uturn.up.circle.fill")
            .font(.caption.weight(.semibold))
            .foregroundStyle(Theme.accent)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Theme.surface.opacity(0.92), in: Capsule())
    }
}

/// Prominent full-focus transition card displayed for ~2 seconds in Mix mode when switching
/// body groups (Eyes -> Neck -> Back -> Eyes), featuring a large 60pt icon and movement cue.
public struct ExerciseTransitionOverlay: View {
    let exercise: RoundExerciseType
    let remainingTime: TimeInterval
    let language: AppLanguage

    public init(exercise: RoundExerciseType, remainingTime: TimeInterval, language: AppLanguage) {
        self.exercise = exercise
        self.remainingTime = remainingTime
        self.language = language
    }

    public var body: some View {
        let tint = exercise.isStretch ? Theme.hitGreen : Theme.accent
        let progress = max(0, min(1, 1.0 - (remainingTime / 2.0)))

        VStack(spacing: 18) {
            ZStack {
                Circle()
                    .fill(tint.opacity(0.16))
                    .frame(width: 112, height: 112)
                Circle()
                    .stroke(tint.opacity(0.35), lineWidth: 3)
                    .frame(width: 112, height: 112)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(tint, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .frame(width: 112, height: 112)
                Image(systemName: exercise.symbolName)
                    .font(.system(size: 50, weight: .semibold))
                    .foregroundStyle(tint)
            }

            VStack(spacing: 8) {
                Text(exercise.transitionTitle(lang: language))
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.textPrimary)
                    .multilineTextAlignment(.center)

                Text(exercise.movementPrompt(lang: language))
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, 26)
        .padding(.vertical, 30)
        .frame(maxWidth: .infinity)
        .background(Theme.surface.opacity(0.96), in: RoundedRectangle(cornerRadius: 28))
        .overlay(
            RoundedRectangle(cornerRadius: 28)
                .stroke(tint.opacity(0.45), lineWidth: 1.5)
        )
        .padding(.horizontal, 24)
        .transition(.scale(scale: 0.92).combined(with: .opacity))
    }
}
