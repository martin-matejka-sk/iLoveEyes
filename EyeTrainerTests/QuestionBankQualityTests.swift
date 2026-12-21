import XCTest
@testable import EyeTrainer

@MainActor
final class QuestionBankQualityTests: XCTestCase {

    func testGrayZoneQuestionsAreStrictlyExcludedFromActiveSelection() {
        let questions = [
            QuizQuestion(id: 1, text: "Verified true?", answer: true, category: "Science", level: 1, verifiability: .verified),
            QuizQuestion(id: 2, text: "Verified false?", answer: false, category: "Science", level: 1, verifiability: .verified),
            QuizQuestion(id: 3, text: "Is Swift better than Python?", answer: true, category: "Science", level: 1, verifiability: .grayZone)
        ]

        let bank = QuestionBank(questions: questions, language: .en, categories: [.science])
        XCTAssertEqual(bank.filteredQuestions.count, 2)
        XCTAssertFalse(bank.filteredQuestions.contains { $0.id == 3 })

        for _ in 0..<20 {
            let picked = bank.nextQuestion(level: 1)
            XCTAssertNotEqual(picked.verifiability, .grayZone)
            XCTAssertNotEqual(picked.id, 3)
        }
    }

    func testStretchSelectionAvoidsNegatedStatementsWhenNonNegatedExist() {
        let questions = [
            QuizQuestion(id: 10, text: "Does light travel faster than sound?", answer: true, category: "Science", level: 1, hasNegation: false),
            QuizQuestion(id: 11, text: "Does light NOT travel slower than sound?", answer: true, category: "Science", level: 1, hasNegation: true),
            QuizQuestion(id: 12, text: "Is the Sun a planet?", answer: false, category: "Science", level: 1, hasNegation: false),
            QuizQuestion(id: 13, text: "Is the Sun NOT a star?", answer: false, category: "Science", level: 1, hasNegation: true)
        ]

        let bank = QuestionBank(questions: questions, language: .en, categories: [.science], cooldownWindowSize: 0)
        bank.resetSessionBalance()

        // First 2 stretch draws (1 true + 1 false) must pick the non-negated statements (10 and 12).
        let firstTwo = [
            bank.nextQuestion(level: 1, enforceBalancedSides: true),
            bank.nextQuestion(level: 1, enforceBalancedSides: true)
        ]
        XCTAssertTrue(firstTwo.allSatisfy { !$0.hasNegation })
        XCTAssertEqual(Set(firstTwo.map(\.id)), Set([10, 12]))
    }

    func testCooldownWindowPreventsRepeatingRecentQuestionIDs() {
        let questions = (1...20).map { i in
            QuizQuestion(id: i, text: "Question \(i)?", answer: i % 2 == 0, category: "Science", level: 1)
        }

        let bank = QuestionBank(
            questions: questions,
            language: .en,
            categories: [.science],
            cooldownWindowSize: 16
        )

        var seen: [Int] = []
        for _ in 0..<16 {
            let q = bank.nextQuestion(level: 1, enforceBalancedSides: true)
            XCTAssertFalse(seen.contains(q.id), "Question \(q.id) repeated inside cooldown window")
            seen.append(q.id)
        }
        XCTAssertEqual(Set(seen).count, 16)
        XCTAssertEqual(bank.recentCooldownIDs.count, 16)
    }

    func testBundledSKAndENQuestionBanksMeetRebalanceAndQualityRules() {
        for lang in [AppLanguage.sk, AppLanguage.en] {
            let bank = QuestionBank.loadBundled(
                language: lang,
                categories: QuizCategory.defaultTriviaSelection,
                persistCooldown: false
            )
            let counts = bank.countsByCategory()

            // Math must be compact (~200) and excluded from defaultTriviaSelection
            XCTAssertEqual(counts[.math], 200, "Expected 200 light math questions for \(lang)")
            XCTAssertFalse(QuizCategory.defaultTriviaSelection.contains(.math))
            XCTAssertTrue(QuizCategory.defaultTriviaSelection.contains(.bodyAndMyths))

            // New Body & Myths category and boosted History/Nature/Science must be populated
            XCTAssertGreaterThanOrEqual(counts[.bodyAndMyths] ?? 0, 35, "Missing Body & Myths for \(lang)")
            XCTAssertGreaterThanOrEqual(counts[.history] ?? 0, 90, "History under-populated for \(lang)")
            XCTAssertGreaterThanOrEqual(counts[.nature] ?? 0, 120, "Nature under-populated for \(lang)")

            // Strict quality invariants across all active questions
            let active = bank.filteredQuestions
            XCTAssertGreaterThanOrEqual(active.count, 840)
            let trueCount = active.filter(\.answer).count
            let ratio = Double(trueCount) / Double(active.count)
            XCTAssertTrue((0.45...0.55).contains(ratio), "Imbalanced T/F ratio \(ratio) for \(lang)")

            var seenIDs = Set<Int>()
            for q in active {
                XCTAssertTrue(seenIDs.insert(q.id).inserted, "Duplicate ID \(q.id) in \(lang)")
                XCTAssertNotEqual(q.verifiability, .grayZone)
                if let exp = q.explanation {
                    XCTAssertLessThanOrEqual(exp.count, 120, "Explanation > 120 chars for ID \(q.id)")
                    XCTAssertFalse(exp.lowercased().hasPrefix("nie je pravda, že"))
                    XCTAssertFalse(exp.lowercased().hasPrefix("it is not true that"))
                }
            }
        }
    }
}
