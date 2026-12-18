import SwiftUI

/// In-app offline Privacy Policy sheet (Guideline 5.1.1) detailing TrueDepth RAM-only processing.
public struct PrivacyPolicySheetView: View {
    public let language: AppLanguage
    @Environment(\.dismiss) private var dismiss

    public init(language: AppLanguage) {
        self.language = language
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 10) {
                        Image(systemName: "lock.shield.fill")
                            .font(.title2)
                            .foregroundStyle(Theme.hitGreen)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(L10n.t(.privacyCardTitle, lang: language))
                                .font(.headline)
                                .foregroundStyle(Theme.textPrimary)
                            Text("App Privacy: Data Not Collected")
                                .font(.caption)
                                .foregroundStyle(Theme.hitGreen)
                        }
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.surface, in: RoundedRectangle(cornerRadius: 14))

                    policySection(
                        title: "TrueDepth Camera & Face Data",
                        body: "iLoveEyes uses ARKit and the front TrueDepth camera exclusively to detect real-time horizontal eye-gaze direction (Left / Center / Right) and head framing during active breaks. All frames are processed strictly in volatile RAM on your iPhone and discarded immediately. 0% video, photos, face meshes, or biometric identifiers are ever recorded, stored, or shared with any third party."
                    )

                    policySection(
                        title: "Local Preferences & Reminders",
                        body: "Your settings, daily break goal, and Workday Streak are stored exclusively on your device in UserDefaults. Optional break reminders are scheduled locally via Apple UserNotifications without any remote server."
                    )

                    policySection(
                        title: "Non-Medical Wellness Disclaimer",
                        body: L10n.t(.disclaimerText, lang: language)
                    )

                    if let url = URL(string: "https://martin-matejka-sk.github.io/iLoveEyes/privacy-policy.html") {
                        Link(destination: url) {
                            Label("Open Full Privacy Policy Online", systemImage: "safari")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Theme.accent)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Theme.surface, in: RoundedRectangle(cornerRadius: 12))
                        }
                    }
                }
                .padding(20)
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("Privacy Policy")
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

    private func policySection(title: String, body: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Theme.accent)
            Text(body)
                .font(.footnote)
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 14))
    }
}
