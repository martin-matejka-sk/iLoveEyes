import StoreKit
import SwiftUI

public struct SessionSummaryView: View {
    public let stats: SessionStats
    public let language: AppLanguage
    public let exerciseMode: ExerciseMode
    public let breaksToday: Int
    public let dailyGoal: Int
    public let workdayStreak: Int
    public let shouldRequestReview: Bool
    public let showILoveReadPromo: Bool
    public let onReviewRequested: () -> Void
    public let onPlayAgain: () -> Void
    public let onReturnHome: () -> Void

    @Environment(\.requestReview) private var requestReview

    public var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack(spacing: 20) {
                Spacer(minLength: 8)

                VStack(spacing: 8) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 38, weight: .light))
                        .foregroundStyle(Theme.accent)

                    Text(exerciseMode.summaryTitle(lang: language))
                        .font(.title2.bold())
                        .foregroundStyle(Theme.textPrimary)

                    Text(exerciseMode.summarySubtitle(lang: language))
                        .font(.subheadline)
                        .foregroundStyle(Theme.textSecondary)
                        .multilineTextAlignment(.center)
                        .lineLimit(nil)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 24)
                }

                // Daily goal + streak pills (unified "Goal met" emerald badge matching HomeView)
                HStack(spacing: 10) {
                    let goalMet = breaksToday >= max(1, dailyGoal)
                    HStack(spacing: 5) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.caption)
                        Text("\(breaksToday)/\(max(1, dailyGoal))")
                            .monospacedDigit()
                        if goalMet {
                            Text("• \(L10n.t(.goalCompletedBadge, lang: language))")
                                .lineLimit(1)
                                .minimumScaleFactor(0.85)
                        }
                    }
                    .foregroundStyle(goalMet ? Theme.hitGreen : Theme.accent)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(
                        goalMet ? Theme.hitGreen.opacity(0.16) : Theme.surface,
                        in: Capsule()
                    )

                    Label("\(workdayStreak)d", systemImage: "flame.fill")
                        .foregroundStyle(workdayStreak > 0 ? Theme.warningAmber : Theme.textSecondary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(Theme.surface, in: Capsule())
                }
                .font(.caption.weight(.semibold))

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    statCard(title: L10n.t(.scoreLabel, lang: language), value: "\(stats.score)", color: Theme.accent)
                    statCard(title: L10n.t(.hitsLabel, lang: language), value: "\(stats.hits)", color: Theme.hitGreen)
                    statCard(title: L10n.t(.missesLabel, lang: language), value: "\(stats.misses)", color: Theme.missYellow)
                    statCard(title: L10n.t(.timeoutsLabel, lang: language), value: "\(stats.timeouts)", color: Theme.warningAmber)
                }
                .padding(.horizontal, 24)

                HStack(spacing: 20) {
                    Label("\(stats.roundsCompleted)", systemImage: "repeat")
                    Label(formattedDuration(stats.totalExerciseSeconds), systemImage: "clock")
                }
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)

                // Subtle, native cross-promo card for iLoveRead (never on 1st session or review session)
                if showILoveReadPromo {
                    ILoveReadPromoCard(language: language, compact: true)
                        .padding(.horizontal, 24)
                }

                Spacer(minLength: 8)

                VStack(spacing: 10) {
                    Button(action: onPlayAgain) {
                        Text(L10n.t(.playAgain, lang: language))
                            .font(.headline)
                            .foregroundStyle(Theme.background)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Theme.accent, in: RoundedRectangle(cornerRadius: 16))
                    }

                    Button(action: onReturnHome) {
                        Text(L10n.t(.returnHome, lang: language))
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(Theme.textSecondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 20)
            }
        }
        .task {
            if shouldRequestReview {
                try? await Task.sleep(nanoseconds: 600_000_000)
                requestReview()
                onReviewRequested()
            }
        }
    }

    private func statCard(title: String, value: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Text(value)
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(color)
                .monospacedDigit()
            Text(title)
                .font(.caption.weight(.medium))
                .foregroundStyle(Theme.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 16))
    }

    private func formattedDuration(_ seconds: TimeInterval) -> String {
        let total = Int(seconds.rounded())
        let mins = total / 60
        let secs = total % 60
        return String(format: "%d:%02d", mins, secs)
    }
}
