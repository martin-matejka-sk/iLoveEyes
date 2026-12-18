import Foundation

public struct QuizQuestion: Sendable, Equatable, Codable, Identifiable {
    public let id: Int
    public let text: String
    public let answer: Bool
    public let category: String
    /// Difficulty level: 1 (Easy), 2 (Medium), 3 (Hard).
    public let level: Int
    /// Localized correct-fact explanation shown on the result screen for `false` (NO) questions.
    public let explanation: String?

    public var correctSide: GazeSide {
        .side(forAnswer: answer)
    }

    public init(
        id: Int,
        text: String,
        answer: Bool,
        category: String,
        level: Int = 1,
        explanation: String? = nil
    ) {
        self.id = id
        self.text = text
        self.answer = answer
        self.category = category
        self.level = level
        self.explanation = explanation
    }
}
