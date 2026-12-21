import SwiftUI

/// Compact 4-mode break selector card (Eyes / Neck / Back / Mix) displayed on HomeView.
public struct ExerciseModeSelectorCard: View {
    @Binding var selectedMode: ExerciseMode
    let language: AppLanguage

    public init(selectedMode: Binding<ExerciseMode>, language: AppLanguage) {
        self._selectedMode = selectedMode
        self.language = language
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(L10n.t(.modeSectionTitle, lang: language))
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.accent)

            HStack(spacing: 8) {
                ForEach(ExerciseMode.allCases) { mode in
                    let isSelected = (selectedMode == mode)
                    Button {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            selectedMode = mode
                        }
                    } label: {
                        VStack(spacing: 5) {
                            Image(systemName: mode.symbolName)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(isSelected ? Theme.accent : Theme.textSecondary)
                            Text(mode.label(lang: language))
                                .font(.caption.weight(isSelected ? .bold : .medium))
                                .foregroundStyle(isSelected ? Theme.textPrimary : Theme.textSecondary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            isSelected ? Theme.accent.opacity(0.14) : Theme.surfaceElevated,
                            in: RoundedRectangle(cornerRadius: 12)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(
                                    isSelected ? Theme.accent.opacity(0.85) : Theme.textSecondary.opacity(0.14),
                                    lineWidth: isSelected ? 1.5 : 1
                                )
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }

            Text(selectedMode.description(lang: language))
                .font(.caption)
                .foregroundStyle(Theme.textPrimary.opacity(0.9))
                .fixedSize(horizontal: false, vertical: true)

            if selectedMode.needsStationaryPhoneTip {
                HStack(alignment: .top, spacing: 6) {
                    Image(systemName: "iphone.gen3")
                        .font(.caption2)
                        .foregroundStyle(Theme.accent)
                        .padding(.top, 1)
                    Text(L10n.t(.modeStationaryPhoneTip, lang: language))
                        .font(.caption2)
                        .foregroundStyle(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal, 20)
    }
}
