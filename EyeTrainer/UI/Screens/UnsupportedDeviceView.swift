import SwiftUI

/// Friendly hardware compatibility screen displayed in Release builds on devices
/// without a front TrueDepth (Face ID) camera (e.g., iPhone SE).
public struct UnsupportedDeviceView: View {
    public let language: AppLanguage

    public init(language: AppLanguage) {
        self.language = language
    }

    public var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack(spacing: 20) {
                Spacer()

                ZStack {
                    Circle()
                        .fill(Theme.warningAmber.opacity(0.14))
                        .frame(width: 84, height: 84)
                    Image(systemName: "faceid")
                        .font(.system(size: 38, weight: .light))
                        .foregroundStyle(Theme.warningAmber)
                }

                Text(L10n.t(.trueDepthRequiredTitle, lang: language))
                    .font(.title2.bold())
                    .foregroundStyle(Theme.textPrimary)
                    .multilineTextAlignment(.center)

                Text(L10n.t(.trueDepthRequiredBody, lang: language))
                    .font(.subheadline)
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)

                Spacer()
            }
        }
    }
}
