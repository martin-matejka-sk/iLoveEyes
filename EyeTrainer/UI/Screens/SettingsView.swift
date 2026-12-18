import SwiftUI

public struct SettingsView: View {
    @Binding var settings: GameSettings
    let reminderService: BreakReminderService
    let onCalibrate: () -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var snoozeConfirmed = false
    @State private var showingPrivacyPolicy = false

    private let roundOptions: [Int?] = [5, 8, 12, nil]
    private let dailyGoalOptions: [Int] = [3, 5, 8, 10]
    private let intervalOptions: [Int] = [20, 45, 60]
    private var lang: AppLanguage { settings.language }

    public var body: some View {
        NavigationStack {
            Form {
                // Break Reminders & Snooze
                Section(L10n.t(.remindersSection, lang: lang)) {
                    Toggle(L10n.t(.remindersEnable, lang: lang), isOn: $settings.reminder.isEnabled)
                        .tint(Theme.accent)

                    if settings.reminder.isEnabled {
                        Picker(L10n.t(.remindersInterval, lang: lang), selection: $settings.reminder.intervalMinutes) {
                            ForEach(intervalOptions, id: \.self) { mins in
                                Text("\(mins) min").tag(mins)
                            }
                        }
                        .pickerStyle(.segmented)

                        VStack(alignment: .leading, spacing: 8) {
                            Text(L10n.t(.remindersWorkHours, lang: lang))

                            HStack(spacing: 12) {
                                Picker("", selection: $settings.reminder.startHour) {
                                    ForEach(6..<22, id: \.self) { hour in
                                        Text(String(format: "%02d:00", hour)).tag(hour)
                                    }
                                }
                                .labelsHidden()
                                .pickerStyle(.menu)
                                .fixedSize()
                                .tint(Theme.accent)
                                .onChange(of: settings.reminder.startHour) { _, newStart in
                                    if settings.reminder.endHour <= newStart {
                                        settings.reminder.endHour = min(23, newStart + 1)
                                    }
                                }

                                Text("–")
                                    .foregroundStyle(Theme.textSecondary)

                                Picker("", selection: $settings.reminder.endHour) {
                                    ForEach(max(settings.reminder.startHour + 1, 7)..<24, id: \.self) { hour in
                                        Text(String(format: "%02d:00", hour)).tag(hour)
                                    }
                                }
                                .labelsHidden()
                                .pickerStyle(.menu)
                                .fixedSize()
                                .tint(Theme.accent)

                                Spacer()
                            }
                        }

                        Toggle(L10n.t(.remindersWeekdaysOnly, lang: lang), isOn: $settings.reminder.weekdaysOnly)
                            .tint(Theme.accent)

                        Button {
                            Task {
                                await reminderService.scheduleSnooze(minutes: 10, language: lang)
                                snoozeConfirmed = true
                            }
                        } label: {
                            HStack {
                                Label(
                                    snoozeConfirmed
                                        ? L10n.t(.remindersSnoozeConfirmed, lang: lang)
                                        : L10n.t(.remindersSnooze10, lang: lang),
                                    systemImage: snoozeConfirmed ? "checkmark.circle.fill" : "clock.arrow.circlepath"
                                )
                                .foregroundStyle(snoozeConfirmed ? Theme.hitGreen : Theme.accent)
                            }
                        }
                    }
                }

                // Daily Goal
                Section(L10n.t(.dailyGoalLabel, lang: lang)) {
                    Picker(L10n.t(.dailyGoalLabel, lang: lang), selection: $settings.dailyBreakGoal) {
                        ForEach(dailyGoalOptions, id: \.self) { count in
                            Text("\(count)").tag(count)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                // Topics
                Section(L10n.t(.categoriesTitle, lang: lang)) {
                    ForEach(QuizCategory.allCases) { category in
                        Toggle(
                            isOn: Binding(
                                get: { settings.selectedCategories.contains(category) },
                                set: { enabled in
                                    var updated = settings.selectedCategories
                                    if enabled {
                                        updated.insert(category)
                                    } else if updated.count > 1 {
                                        updated.remove(category)
                                    }
                                    settings.selectedCategories = updated
                                }
                            )
                        ) {
                            Label(category.label(lang: lang), systemImage: category.symbolName)
                        }
                        .tint(Theme.accent)
                    }
                }

                Section(L10n.t(.language, lang: lang)) {
                    Picker(L10n.t(.language, lang: lang), selection: $settings.language) {
                        ForEach(AppLanguage.allCases) { option in
                            Text(option.displayName).tag(option)
                        }
                    }
                    .tint(Theme.accent)
                }

                Section(L10n.t(.settings, lang: lang)) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(L10n.t(.readingTime, lang: lang))
                            Spacer()
                            Text("\(Int(settings.readingInterval)) s")
                                .foregroundStyle(Theme.accent)
                                .monospacedDigit()
                        }
                        Slider(value: $settings.readingInterval, in: 2...12, step: 1)
                            .tint(Theme.accent)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(L10n.t(.answeringTime, lang: lang))
                            Spacer()
                            Text("\(Int(settings.answeringInterval)) s")
                                .foregroundStyle(Theme.accent)
                                .monospacedDigit()
                        }
                        Slider(value: $settings.answeringInterval, in: 2...8, step: 1)
                            .tint(Theme.accent)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(L10n.t(.detectionGrace, lang: lang))
                            Spacer()
                            Text(String(format: "%.2f s", settings.detectionGraceDelay))
                                .foregroundStyle(Theme.accent)
                                .monospacedDigit()
                        }
                        Slider(value: $settings.detectionGraceDelay, in: 0.5...1.0, step: 0.25)
                            .tint(Theme.accent)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(L10n.t(.resultDisplayTime, lang: lang))
                            Spacer()
                            Text(String(format: "%.1f s", settings.resultDisplayDuration))
                                .foregroundStyle(Theme.accent)
                                .monospacedDigit()
                        }
                        Slider(value: $settings.resultDisplayDuration, in: 1.0...10.0, step: 0.5)
                            .tint(Theme.accent)
                    }
                }

                Section(L10n.t(.difficultyTitle, lang: lang)) {
                    Picker(L10n.t(.difficultyTitle, lang: lang), selection: $settings.difficultyMode) {
                        ForEach(DifficultyMode.allCases) { mode in
                            Text(mode.label(lang: lang)).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section(L10n.t(.sessionLength, lang: lang)) {
                    Picker(L10n.t(.questionCount, lang: lang), selection: $settings.totalRounds) {
                        ForEach(roundOptions, id: \.self) { option in
                            Text(option.map { "\($0)" } ?? L10n.t(.endless, lang: lang))
                                .tag(option)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("TrueDepth") {
                    Button {
                        dismiss()
                        onCalibrate()
                    } label: {
                        Label(L10n.t(.calibrateNow, lang: lang), systemImage: "scope")
                            .foregroundStyle(Theme.accent)
                    }

                    Toggle(L10n.t(.glassesMode, lang: lang), isOn: $settings.glassesMode)
                        .tint(Theme.accent)

                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(L10n.t(.headTolerance, lang: lang))
                            Spacer()
                            Text("\(Int(settings.headTurnToleranceDegrees))°")
                                .foregroundStyle(Theme.accent)
                                .monospacedDigit()
                        }
                        Slider(value: $settings.headTurnToleranceDegrees, in: 10...25, step: 1)
                            .tint(Theme.accent)
                    }

                    Toggle(L10n.t(.sensorDiagnostics, lang: lang), isOn: $settings.showDiagnosticsHUD)
                        .tint(Theme.accent)
                }

                Section("Audio & Haptics") {
                    Toggle(L10n.t(.zenSounds, lang: lang), isOn: $settings.soundEnabled)
                        .tint(Theme.accent)
                    Toggle(L10n.t(.haptics, lang: lang), isOn: $settings.hapticsEnabled)
                        .tint(Theme.accent)
                }

                // More from Developer (iLoveRead cross-promo via native SKStoreProductViewController)
                Section(L10n.t(.promoSectionTitle, lang: lang)) {
                    ILoveReadPromoCard(language: lang, compact: false)
                        .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0))
                        .listRowBackground(Color.clear)
                }

                // About & Non-Medical Wellness Disclaimer
                Section(L10n.t(.aboutSectionTitle, lang: lang)) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 6) {
                            Image(systemName: "lock.shield.fill")
                                .font(.caption)
                                .foregroundStyle(Theme.hitGreen)
                            Text(L10n.t(.privacyBadgeShort, lang: lang))
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Theme.textPrimary)
                        }

                        Text(L10n.t(.disclaimerText, lang: lang))
                            .font(.caption)
                            .foregroundStyle(Theme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.vertical, 4)

                    Button {
                        showingPrivacyPolicy = true
                    } label: {
                        HStack {
                            Label("Privacy Policy (TrueDepth)", systemImage: "doc.text.fill")
                                .foregroundStyle(Theme.accent)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(Theme.textSecondary)
                        }
                    }
                }
            }
            .sheet(isPresented: $showingPrivacyPolicy) {
                PrivacyPolicySheetView(language: lang)
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle(L10n.t(.settings, lang: lang))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(L10n.t(.done, lang: lang)) { dismiss() }
                        .foregroundStyle(Theme.accent)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
