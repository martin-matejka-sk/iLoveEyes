import SwiftUI
import UIKit

public struct HomeView: View {
    @Bindable var engine: GameEngine
    let progressStore: ProgressStore
    let reminderService: BreakReminderService
    let cameraState: CameraAccessState
    @Binding var useMockMode: Bool
    let isTrueDepthAvailable: Bool
    let onStart: () -> Void
    let onStartLiveTest: () -> Void

    @State private var showingSettings = false
    @State private var showingHelp = false

    private var lang: AppLanguage { engine.settings.language }

    public var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack(spacing: 0) {
                // Top bar
                HStack {
                    Text(lang.displayName)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(Theme.textSecondary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(Theme.surface, in: Capsule())

                    Spacer()

                    if engine.settings.reminder.isEnabled {
                        HStack(spacing: 4) {
                            Image(systemName: "bell.fill")
                                .font(.caption2)
                            Text("\(engine.settings.reminder.intervalMinutes)m")
                                .font(.caption2.weight(.semibold))
                                .monospacedDigit()
                        }
                        .foregroundStyle(Theme.accent)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .background(Theme.surface, in: Capsule())
                        .onTapGesture { showingSettings = true }
                    }

                    Button {
                        showingHelp = true
                    } label: {
                        Image(systemName: "questionmark")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(Theme.accent)
                            .frame(width: 40, height: 40)
                            .background(Theme.surface, in: Circle())
                    }
                    .accessibilityLabel(L10n.t(.howToPlay, lang: lang))

                    Button {
                        showingSettings = true
                    } label: {
                        Image(systemName: "slider.horizontal.3")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundStyle(Theme.textPrimary)
                            .padding(11)
                            .background(Theme.surface, in: Circle())
                    }
                    .accessibilityLabel(L10n.t(.settings, lang: lang))
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        // Brand header
                        VStack(spacing: 8) {
                            ZStack {
                                Circle()
                                    .fill(Theme.accent.opacity(0.14))
                                    .frame(width: 68, height: 68)
                                Image(systemName: engine.settings.exerciseMode.symbolName)
                                    .font(.system(size: 30, weight: .light))
                                    .foregroundStyle(Theme.accent)
                            }

                            Text("iLoveReset")
                                .font(.system(size: 30, weight: .semibold, design: .rounded))
                                .foregroundStyle(Theme.textPrimary)

                            Text("\(engine.settings.estimatedDurationLabel) • \(engine.settings.exerciseMode.subtitle(lang: lang)) • \(engine.totalAvailableQuestions)")
                                .font(.subheadline)
                                .foregroundStyle(Theme.textSecondary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.82)
                                .padding(.horizontal, 16)
                        }
                        .padding(.top, 8)

                        // Daily Goal & Workday Streak card
                        dailyProgressCard

                        // Break Mode selector (Eyes / Neck / Back / Mix)
                        ExerciseModeSelectorCard(
                            selectedMode: $engine.settings.exerciseMode,
                            language: lang
                        )

                        // Topic filter chips (Curiosity Gap trivia categories)
                        categorySelectorCard

                        // Compact concrete rules + privacy guarantee
                        VStack(alignment: .leading, spacing: 8) {
                            Text(L10n.t(.howToPlay, lang: lang))
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(Theme.accent)

                            ruleRow(number: "1", text: L10n.t(.rule1, lang: lang))
                            ruleRow(number: "2", text: engine.settings.exerciseMode.rule2Text(lang: lang))
                            ruleRow(number: "3", text: engine.settings.exerciseMode.rule3Text(lang: lang))

                            HStack(spacing: 6) {
                                Image(systemName: "lock.shield.fill")
                                    .font(.caption2)
                                    .foregroundStyle(Theme.hitGreen)
                                Text(L10n.t(.privacyBadgeShort, lang: lang))
                                    .font(.caption2.weight(.medium))
                                    .foregroundStyle(Theme.textSecondary)
                            }
                            .padding(.top, 4)
                        }
                        .padding(15)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 16))
                        .padding(.horizontal, 20)

                        // Quick session timing pills
                        HStack(spacing: 10) {
                            infoPill(icon: "book", text: "\(Int(engine.settings.readingInterval))s")
                            infoPill(icon: "eye", text: "\(Int(engine.settings.answeringInterval))s")
                            infoPill(
                                icon: "repeat",
                                text: engine.settings.totalRounds.map { "\($0)" } ?? L10n.t(.endless, lang: lang)
                            )
                        }

                        #if DEBUG
                        // Developer-only TrueDepth / Mock switch (never shipped in Release)
                        VStack(spacing: 8) {
                            Toggle(isOn: $useMockMode) {
                                HStack(spacing: 10) {
                                    Image(systemName: useMockMode ? "hand.draw" : "faceid")
                                        .foregroundStyle(Theme.accent)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(useMockMode ? L10n.t(.mockMode, lang: lang) : L10n.t(.trueDepthMode, lang: lang))
                                            .font(.subheadline.weight(.medium))
                                            .foregroundStyle(Theme.textPrimary)
                                        if !isTrueDepthAvailable {
                                            Text(L10n.t(.trueDepthUnavailable, lang: lang))
                                                .font(.caption)
                                                .foregroundStyle(Theme.warningAmber)
                                        }
                                    }
                                }
                            }
                            .tint(Theme.accent)
                            .disabled(!isTrueDepthAvailable)
                        }
                        .padding(14)
                        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 16))
                        .padding(.horizontal, 20)
                        #endif
                    }
                    .padding(.bottom, 16)
                }

                // Bottom CTA (with graceful camera-denied recovery)
                VStack(spacing: 10) {
                    if cameraState == .deniedOrRestricted && !useMockMode {
                        Text(L10n.t(.cameraDeniedHint, lang: lang))
                            .font(.caption)
                            .foregroundStyle(Theme.warningAmber)
                            .multilineTextAlignment(.center)

                        Button {
                            if let url = URL(string: UIApplication.openSettingsURLString) {
                                UIApplication.shared.open(url)
                            }
                        } label: {
                            Label(L10n.t(.openSettings, lang: lang), systemImage: "gear")
                                .font(.headline)
                                .foregroundStyle(Theme.background)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(Theme.warningAmber, in: RoundedRectangle(cornerRadius: 18))
                        }
                    } else {
                        Button(action: onStart) {
                            Text(engine.settings.exerciseMode.startButtonTitle(lang: lang))
                                .font(.headline)
                                .foregroundStyle(Theme.background)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 17)
                                .background(Theme.accent, in: RoundedRectangle(cornerRadius: 18))
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 18)
                .background(Theme.background)
            }
        }
        .sheet(isPresented: $showingSettings) {
            SettingsView(
                settings: $engine.settings,
                reminderService: reminderService,
                onCalibrate: { engine.startStandaloneCalibration() }
            )
        }
        .sheet(isPresented: $showingHelp) {
            GazeTutorialSheet(
                language: lang,
                initialMode: engine.settings.exerciseMode,
                onStartLiveTest: onStartLiveTest
            )
        }
    }

    // MARK: - Daily Progress & Workday Streak

    private var dailyProgressCard: some View {
        let breaksToday = progressStore.breaksToday()
        let goal = max(1, engine.settings.dailyBreakGoal)
        let progress = min(1.0, Double(breaksToday) / Double(goal))
        let streak = progressStore.workdayStreak()

        return HStack(spacing: 16) {
            ZStack {
                Circle()
                    .stroke(Theme.surfaceElevated, lineWidth: 5)
                    .frame(width: 48, height: 48)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        breaksToday >= goal ? Theme.hitGreen : Theme.accent,
                        style: StrokeStyle(lineWidth: 5, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .frame(width: 48, height: 48)
                Text("\(breaksToday)/\(goal)")
                    .font(.caption.bold())
                    .foregroundStyle(Theme.textPrimary)
                    .monospacedDigit()
            }

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(L10n.t(.todayBreaks, lang: lang))
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)

                    if breaksToday >= goal {
                        HStack(spacing: 3) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.caption2)
                            Text(L10n.t(.goalCompletedBadge, lang: lang))
                                .font(.caption2.weight(.semibold))
                                .lineLimit(1)
                        }
                        .foregroundStyle(Theme.hitGreen)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(Theme.hitGreen.opacity(0.16), in: Capsule())
                    }
                }
                Text("\(L10n.t(.workdayStreak, lang: lang)): \(streak)d")
                    .font(.caption)
                    .foregroundStyle(Theme.textSecondary)
            }

            Spacer()

            HStack(spacing: 4) {
                Image(systemName: streak > 0 ? "flame.fill" : "calendar")
                    .font(.subheadline)
                    .foregroundStyle(streak > 0 ? Theme.warningAmber : Theme.textSecondary)
                Text("\(streak)")
                    .font(.headline.bold())
                    .foregroundStyle(Theme.textPrimary)
                    .monospacedDigit()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Theme.surfaceElevated, in: Capsule())
        }
        .padding(14)
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal, 20)
    }

    // MARK: - Category Selector Chips

    private var categorySelectorCard: some View {
        let columns = [
            GridItem(.flexible(), spacing: 8),
            GridItem(.flexible(), spacing: 8)
        ]

        return VStack(alignment: .leading, spacing: 10) {
            Text(L10n.t(.categoriesTitle, lang: lang))
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.accent)

            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(QuizCategory.allCases) { category in
                    let isSelected = engine.settings.selectedCategories.contains(category)
                    Button {
                        toggleCategory(category)
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: category.symbolName)
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(isSelected ? Theme.accent : Theme.textSecondary.opacity(0.8))
                            Text(category.label(lang: lang))
                                .font(.caption.weight(isSelected ? .semibold : .medium))
                                .foregroundStyle(isSelected ? Theme.textPrimary : Theme.textSecondary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.82)
                            Spacer(minLength: 0)
                            if isSelected {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundStyle(Theme.accent)
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 9)
                        .frame(maxWidth: .infinity)
                        .background(
                            isSelected ? Theme.accent.opacity(0.10) : Theme.surfaceElevated,
                            in: RoundedRectangle(cornerRadius: 12)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(
                                    isSelected ? Theme.accent.opacity(0.75) : Theme.textSecondary.opacity(0.16),
                                    lineWidth: isSelected ? 1.2 : 1
                                )
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal, 20)
    }

    private func toggleCategory(_ category: QuizCategory) {
        var updated = engine.settings.selectedCategories
        if updated.contains(category) {
            // Always keep at least one category active
            guard updated.count > 1 else { return }
            updated.remove(category)
        } else {
            updated.insert(category)
        }
        engine.settings.selectedCategories = updated
    }

    private func ruleRow(number: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text(number)
                .font(.caption.bold())
                .foregroundStyle(Theme.background)
                .frame(width: 20, height: 20)
                .background(Theme.accent, in: Circle())
            Text(text)
                .font(.caption)
                .foregroundStyle(Theme.textPrimary.opacity(0.92))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func infoPill(icon: String, text: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.caption2)
                .foregroundStyle(Theme.accent)
            Text(text)
                .font(.caption.weight(.medium))
                .foregroundStyle(Theme.textPrimary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(Theme.surface, in: Capsule())
    }
}
