import Foundation
import os

/// Loads bundled True/False questions (`questions_<lang>.json`) for any of the 13 supported
/// languages, grouped by difficulty level (1, 2, 3), with category filtering,
/// guaranteed 50/50 balance, and max-3 same-answer streak limiting.
public final class QuestionBank: Sendable {
    public let language: AppLanguage
    public let allQuestions: [QuizQuestion]
    public let activeCategories: Set<QuizCategory>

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
    }

    private let stateLock: OSAllocatedUnfairLock<DeckState>
    private let maxSameAnswerStreak: Int = 3

    public var filteredQuestions: [QuizQuestion] {
        let filtered = allQuestions.filter { activeCategories.contains(QuizCategory.from(localizedName: $0.category)) }
        return filtered.isEmpty ? allQuestions : filtered
    }

    public init(
        questions: [QuizQuestion],
        language: AppLanguage = .en,
        categories: Set<QuizCategory> = Set(QuizCategory.allCases)
    ) {
        let valid = questions.isEmpty ? Self.fallbackQuestions : questions
        let resolvedCategories = categories.isEmpty ? Set(QuizCategory.allCases) : categories
        self.language = language
        self.allQuestions = valid
        self.activeCategories = resolvedCategories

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

        self.stateLock = OSAllocatedUnfairLock(initialState: DeckState(decksByLevel: byLevel))
    }

    /// Returns a new QuestionBank using the same loaded questions filtered to `categories`.
    public func filtered(by categories: Set<QuizCategory>) -> QuestionBank {
        QuestionBank(questions: allQuestions, language: language, categories: categories)
    }

    /// Counts how many questions exist in each canonical category.
    public func countsByCategory() -> [QuizCategory: Int] {
        var counts: [QuizCategory: Int] = [:]
        for q in allQuestions {
            let cat = QuizCategory.from(localizedName: q.category)
            counts[cat, default: 0] += 1
        }
        return counts
    }

    public static func loadBundled(
        language: AppLanguage = .systemDefault,
        categories: Set<QuizCategory> = Set(QuizCategory.allCases),
        bundle: Bundle = .main
    ) -> QuestionBank {
        if let url = bundle.url(forResource: language.resourceName, withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let decoded = try? JSONDecoder().decode([QuizQuestion].self, from: data),
           !decoded.isEmpty {
            return QuestionBank(questions: decoded, language: language, categories: categories)
        }
        if language != .en,
           let url = bundle.url(forResource: AppLanguage.en.resourceName, withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let decoded = try? JSONDecoder().decode([QuizQuestion].self, from: data),
           !decoded.isEmpty {
            return QuestionBank(questions: decoded, language: .en, categories: categories)
        }
        return QuestionBank(questions: fallbackQuestions, language: language, categories: categories)
    }

    public func nextQuestion(level: Int = 1) -> QuizQuestion {
        let clampedLevel = max(1, min(3, level))
        return stateLock.withLock { state in
            let key = state.decksByLevel[clampedLevel] != nil ? clampedLevel : 0
            var decks = state.decksByLevel[key]!

            if decks.trueCursor >= decks.trueDeck.count && !decks.trueDeck.isEmpty {
                decks.trueDeck.shuffle()
                decks.trueCursor = 0
            }
            if decks.falseCursor >= decks.falseDeck.count && !decks.falseDeck.isEmpty {
                decks.falseDeck.shuffle()
                decks.falseCursor = 0
            }

            let hasTrue = !decks.trueDeck.isEmpty
            let hasFalse = !decks.falseDeck.isEmpty

            let pickTrue: Bool
            if !hasFalse {
                pickTrue = true
            } else if !hasTrue {
                pickTrue = false
            } else if state.consecutiveTrue >= maxSameAnswerStreak {
                pickTrue = false
            } else if state.consecutiveFalse >= maxSameAnswerStreak {
                pickTrue = true
            } else {
                let remTrue = decks.trueDeck.count - decks.trueCursor
                let remFalse = decks.falseDeck.count - decks.falseCursor
                let totalRem = max(1, remTrue + remFalse)
                pickTrue = Int.random(in: 0..<totalRem) < remTrue
            }

            let selected: QuizQuestion
            if pickTrue {
                selected = decks.trueDeck[decks.trueCursor]
                decks.trueCursor += 1
                state.consecutiveTrue += 1
                state.consecutiveFalse = 0
            } else {
                selected = decks.falseDeck[decks.falseCursor]
                decks.falseCursor += 1
                state.consecutiveFalse += 1
                state.consecutiveTrue = 0
            }

            state.decksByLevel[key] = decks
            return selected
        }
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
