import SwiftUI
import UIKit

/// Single-screen "Trust & Try" onboarding shown on first launch.
/// Explains the hands-free gaze mechanic concretely and gives an explicit on-device
/// privacy guarantee right before the iOS camera permission dialog.
public struct OnboardingView: View {
    @Binding var language: AppLanguage
    let cameraState: CameraAccessState
    let isTrueDepthAvailable: Bool
    let onAllowAndStart: () async -> Void
    let onSkipToHome: () -> Void

    @State private var isRequesting = false

    public var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack(spacing: 20) {
                // Top bar: brand + language selector
                HStack {
                    HStack(spacing: 8) {
                        Image(systemName: "eye")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Theme.accent)
                        Text("iLoveReset")
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(Theme.textPrimary)
                    }

                    Spacer()

                    Menu {
                        ForEach(AppLanguage.allCases) { option in
                            Button(option.displayName) {
                                language = option
                            }
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "globe")
                                .font(.caption)
                            Text(language.displayName)
                                .font(.caption.weight(.medium))
                        }
                        .foregroundStyle(Theme.textSecondary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(Theme.surface, in: Capsule())
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 8)

                Spacer(minLength: 4)

                // Hero visual: smooth 4-second looping vector animation showing far-distance gaze (2+ m past phone)
                VStack(spacing: 14) {
                    GazeTutorialAnimationView(language: language, compact: true)

                    Text(L10n.t(.onboardingTitle, lang: language))
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundStyle(Theme.textPrimary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(L10n.t(.onboardingSubtitle, lang: language))
                        .font(.subheadline)
                        .foregroundStyle(Theme.textSecondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 24)

                // Concrete camera privacy guarantee card (shown directly above CTA, before iOS dialog)
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 10) {
                        Image(systemName: "lock.shield.fill")
                            .font(.title3)
                            .foregroundStyle(Theme.hitGreen)
                        Text(L10n.t(.privacyCardTitle, lang: language))
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Theme.textPrimary)
                    }

                    Text(L10n.t(.privacyCardBody, lang: language))
                        .font(.caption)
                        .foregroundStyle(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)

                    HStack(spacing: 8) {
                        privacyPill(icon: "iphone", text: L10n.t(.privacyPillOnDevice, lang: language))
                        privacyPill(icon: "video.slash.fill", text: L10n.t(.privacyPillNoVideo, lang: language))
                    }
                    .padding(.top, 2)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.surface, in: RoundedRectangle(cornerRadius: 18))
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(Theme.hitGreen.opacity(0.28), lineWidth: 1)
                )
                .padding(.horizontal, 24)

                Spacer(minLength: 4)

                // Primary CTA
                VStack(spacing: 12) {
                    if cameraState == .deniedOrRestricted && isTrueDepthAvailable {
                        Text(L10n.t(.cameraDeniedHint, lang: language))
                            .font(.caption)
                            .foregroundStyle(Theme.warningAmber)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 8)

                        Button {
                            if let url = URL(string: UIApplication.openSettingsURLString) {
                                UIApplication.shared.open(url)
                            }
                        } label: {
                            Label(L10n.t(.openSettings, lang: language), systemImage: "gear")
                                .font(.headline)
                                .foregroundStyle(Theme.background)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(Theme.accent, in: RoundedRectangle(cornerRadius: 18))
                        }
                    } else {
                        Button {
                            guard !isRequesting else { return }
                            isRequesting = true
                            Task {
                                await onAllowAndStart()
                                isRequesting = false
                            }
                        } label: {
                            HStack(spacing: 8) {
                                if isRequesting {
                                    ProgressView()
                                        .tint(Theme.background)
                                }
                                Text(L10n.t(.onboardingCTA, lang: language))
                                    .font(.headline)
                            }
                            .foregroundStyle(Theme.background)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 17)
                            .background(Theme.accent, in: RoundedRectangle(cornerRadius: 18))
                        }
                        .disabled(isRequesting)
                    }

                    Button(action: onSkipToHome) {
                        Text(L10n.t(.onboardingLater, lang: language))
                            .font(.footnote.weight(.medium))
                            .foregroundStyle(Theme.textSecondary)
                            .padding(.vertical, 6)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 20)
            }
        }
    }

    private func privacyPill(icon: String, text: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.caption2)
                .foregroundStyle(Theme.hitGreen)
            Text(text)
                .font(.caption2.weight(.medium))
                .foregroundStyle(Theme.textPrimary.opacity(0.9))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Theme.surfaceElevated, in: Capsule())
    }
}
