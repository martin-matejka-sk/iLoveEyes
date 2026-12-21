import Foundation
import os

/// Loads bundled True/False questions (`questions_<lang>.json`) for any of the 13 supported
/// languages, grouped by difficulty level (1, 2, 3), with category filtering, strict `.grayZone`
/// exclusion, a persistent recent-ID cooldown window (~350 questions), guaranteed 50/50 balance,
/// and negation-safe selection during stretching rounds.
public final class QuestionBank: Sendable {
    public static let defaultCooldownWindowSize: Int = 350
    private static let seenIDsStorageKey = "iloveeyes.seenQuestionIDs.v1"

    public let language: AppLanguage
    public let allQuestions: [QuizQuestion]
    public let activeCategories: Set<QuizCategory>
    public let cooldownWindowSize: Int

    private struct LevelDecks: Sendable {
        var trueDeck: [QuizQuestion]
        var falseDeck: [QuizQuestion]
        var trueCursor: Int = 0
        var falseCursor: Int = 0
    }

    private struct DeckState: Sendable {
        var decksByLevel: [Int: LevelDecks]
        var consecutiveTrue: Int = 0
        var consecutiveFalse: Int = 0
        var stretchTrueCount: Int = 0
        var stretchFalseCount: Int = 0
        var recentIDsQueue: [Int]
        var recentIDsSet: Set<Int>
    }

    private let stateLock: OSAllocatedUnfairLock<DeckState>
    private let persistCooldown: Bool
    private let maxSameAnswerStreak: Int = 3
    private let maxStretchSameAnswerStreak: Int = 2

    /// Eligible questions in the selected categories (always excluding `.grayZone`).
    public var filteredQuestions: [QuizQuestion] {
        let eligible = allQuestions.filter { $0.verifiability != .grayZone }
        let filtered = eligible.filter { activeCategories.contains(QuizCategory.from(localizedName: $0.category)) }
        return filtered.isEmpty ? eligible : filtered
    }

    public init(
        questions: [QuizQuestion],
        language: AppLanguage = .en,
        categories: Set<QuizCategory> = Set(QuizCategory.allCases),
        cooldownWindowSize: Int = QuestionBank.defaultCooldownWindowSize,
        initialRecentIDs: [Int]? = nil,
        persistCooldown: Bool = false
    ) {
        let nonGray = questions.filter { $0.verifiability != .grayZone }
        let valid = nonGray.isEmpty ? Self.fallbackQuestions : nonGray
        let resolvedCategories = categories.isEmpty ? Set(QuizCategory.allCases) : categories
        self.language = language
        self.allQuestions = valid
        self.activeCategories = resolvedCategories
        self.cooldownWindowSize = max(0, cooldownWindowSize)
        self.persistCooldown = persistCooldown

        let pool = valid.filter { resolvedCategories.contains(QuizCategory.from(localizedName: $0.category)) }
        let activePool = pool.isEmpty ? valid : pool

        var byLevel: [Int: LevelDecks] = [:]
        for lvl in 1...3 {
            let lvlQuestions = activePool.filter { $0.level == lvl }
            if !lvlQuestions.isEmpty {
                byLevel[lvl] = LevelDecks(
                    trueDeck: lvlQuestions.filter { $0.answer }.shuffled(),
                    falseDeck: lvlQuestions.filter { !$0.answer }.shuffled()
                )
            }
        }
        // Fallback bucket (level 0) covers all activePool questions when a specific level is sparse/empty.
        byLevel[0] = LevelDecks(
            trueDeck: activePool.filter { $0.answer }.shuffled(),
            falseDeck: activePool.filter { !$0.answer }.shuffled()
        )

        let loadedRecent: [Int]
        if let explicit = initialRecentIDs {
            loadedRecent = Array(explicit.suffix(self.cooldownWindowSize))
        } else if persistCooldown {
            let saved = UserDefaults.standard.array(forKey: Self.seenIDsStorageKey) as? [Int] ?? []
            loadedRecent = Array(saved.suffix(self.cooldownWindowSize))
        } else {
            loadedRecent = []
        }

        self.stateLock = OSAllocatedUnfairLock(
            initialState: DeckState(
                decksByLevel: byLevel,
                recentIDsQueue: loadedRecent,
                recentIDsSet: Set(loadedRecent)
            )
        )
    }

    /// Returns a new QuestionBank using the same loaded questions filtered to `categories`,
    /// preserving the active recent-ID cooldown window.
    public func filtered(by categories: Set<QuizCategory>) -> QuestionBank {
        let currentRecent = stateLock.withLock { $0.recentIDsQueue }
        return QuestionBank(
            questions: allQuestions,
            language: language,
            categories: categories,
            cooldownWindowSize: cooldownWindowSize,
            initialRecentIDs: currentRecent,
            persistCooldown: persistCooldown
        )
    }

    /// Counts how many eligible (non-grayZone) questions exist in each canonical category.
    public func countsByCategory() -> [QuizCategory: Int] {
        var counts: [QuizCategory: Int] = [:]
        for q in allQuestions where q.verifiability != .grayZone {
            let cat = QuizCategory.from(localizedName: q.category)
            counts[cat, default: 0] += 1
        }
        return counts
    }

    public var recentCooldownIDs: [Int] {
        stateLock.withLock { $0.recentIDsQueue }
    }

    public static func loadBundled(
        language: AppLanguage = .systemDefault,
        categories: Set<QuizCategory> = Set(QuizCategory.allCases),
        bundle: Bundle = .main,
        persistCooldown: Bool = true
    ) -> QuestionBank {
        if let url = bundle.url(forResource: language.resourceName, withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let decoded = try? JSONDecoder().decode([QuizQuestion].self, from: data),
           !decoded.isEmpty {
            return QuestionBank(
                questions: decoded,
                language: language,
                categories: categories,
                persistCooldown: persistCooldown
            )
        }
        if language != .en,
           let url = bundle.url(forResource: AppLanguage.en.resourceName, withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let decoded = try? JSONDecoder().decode([QuizQuestion].self, from: data),
           !decoded.isEmpty {
            return QuestionBank(
                questions: decoded,
                language: .en,
                categories: categories,
                persistCooldown: persistCooldown
            )
        }
        return QuestionBank(
            questions: fallbackQuestions,
            language: language,
            categories: categories,
            persistCooldown: persistCooldown
        )
    }

    /// Resets per-session left/right stretch balance counters at the start of a new session.
    public func resetSessionBalance() {
        stateLock.withLock { state in
            state.stretchTrueCount = 0
            state.stretchFalseCount = 0
        }
    }

    public func nextQuestion(level: Int = 1, enforceBalancedSides: Bool = false) -> QuizQuestion {
        let clampedLevel = max(1, min(3, level))
        let (selected, updatedRecent): (QuizQuestion, [Int]?) = stateLock.withLock { state in
            let key = state.decksByLevel[clampedLevel] != nil ? clampedLevel : 0
            var decks = state.decksByLevel[key]!

            let hasTrue = !decks.trueDeck.isEmpty
            let hasFalse = !decks.falseDeck.isEmpty
            let maxStreak = enforceBalancedSides ? maxStretchSameAnswerStreak : maxSameAnswerStreak

            let pickTrue: Bool
            if !hasFalse {
                pickTrue = true
            } else if !hasTrue {
                pickTrue = false
            } else if enforceBalancedSides && (state.stretchTrueCount - state.stretchFalseCount) >= 1 {
                pickTrue = false
            } else if enforceBalancedSides && (state.stretchFalseCount - state.stretchTrueCount) >= 1 {
                pickTrue = true
            } else if state.consecutiveTrue >= maxStreak {
                pickTrue = false
            } else if state.consecutiveFalse >= maxStreak {
                pickTrue = true
            } else {
                let remTrue = max(1, decks.trueDeck.count - decks.trueCursor)
                let remFalse = max(1, decks.falseDeck.count - decks.falseCursor)
                pickTrue = Int.random(in: 0..<(remTrue + remFalse)) < remTrue
            }

            let chosen: QuizQuestion
            if pickTrue {
                chosen = Self.drawFromDeck(
                    deck: &decks.trueDeck,
                    cursor: &decks.trueCursor,
                    recentIDs: state.recentIDsSet,
                    preferNonNegated: enforceBalancedSides
                )
                state.consecutiveTrue += 1
                state.consecutiveFalse = 0
                if enforceBalancedSides { state.stretchTrueCount += 1 }
            } else {
                chosen = Self.drawFromDeck(
                    deck: &decks.falseDeck,
                    cursor: &decks.falseCursor,
                    recentIDs: state.recentIDsSet,
                    preferNonNegated: enforceBalancedSides
                )
                state.consecutiveFalse += 1
                state.consecutiveTrue = 0
                if enforceBalancedSides { state.stretchFalseCount += 1 }
            }

            state.decksByLevel[key] = decks

            var snapshotForDisk: [Int]?
            if cooldownWindowSize > 0 {
                if !state.recentIDsSet.contains(chosen.id) {
                    state.recentIDsQueue.append(chosen.id)
                    state.recentIDsSet.insert(chosen.id)
                    while state.recentIDsQueue.count > cooldownWindowSize {
                        let evicted = state.recentIDsQueue.removeFirst()
                        state.recentIDsSet.remove(evicted)
                    }
                    if persistCooldown {
                        snapshotForDisk = state.recentIDsQueue
                    }
                }
            }
            return (chosen, snapshotForDisk)
        }

        if let updatedRecent {
            UserDefaults.standard.set(updatedRecent, forKey: Self.seenIDsStorageKey)
        }
        return selected
    }

    /// Draws the best available question from `deck`, prioritizing:
    /// 1. Not in recent cooldown AND non-negated (when `preferNonNegated` is true)
    /// 2. Not in recent cooldown
    /// 3. Non-negated (if all cards are in cooldown)
    /// 4. Next sequential card
    private static func drawFromDeck(
        deck: inout [QuizQuestion],
        cursor: inout Int,
        recentIDs: Set<Int>,
        preferNonNegated: Bool
    ) -> QuizQuestion {
        if cursor >= deck.count {
            deck.shuffle()
            cursor = 0
        }

        let remainingIndices = cursor..<deck.count
        let bestIndex: Int? = {
            if preferNonNegated {
                if let idx = remainingIndices.first(where: { !recentIDs.contains(deck[$0].id) && !deck[$0].hasNegation }) {
                    return idx
                }
            }
            if let idx = remainingIndices.first(where: { !recentIDs.contains(deck[$0].id) }) {
                return idx
            }
            if preferNonNegated, let idx = remainingIndices.first(where: { !deck[$0].hasNegation }) {
                return idx
            }
            return nil
        }()

        if let bestIndex, bestIndex != cursor {
            deck.swapAt(cursor, bestIndex)
        }

        let item = deck[cursor]
        cursor += 1
        return item
    }

    public static let fallbackQuestions: [QuizQuestion] = [
        QuizQuestion(
            id: 1,
            text: "Did Oxford University exist before the Aztec Empire?",
            answer: true,
            category: "History & Culture",
            level: 1,
            explanation: "Oxford teaching began around 1096 — over 300 years before the Aztec Empire."
        ),
        QuizQuestion(
            id: 2,
            text: "Is 91 a prime number?",
            answer: false,
            category: "Math & Logic",
            level: 3,
            explanation: "91 = 7 × 13"
        )
    ]
}
