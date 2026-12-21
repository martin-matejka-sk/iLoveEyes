import Foundation

/// Editorial verifiability classification for quiz statements.
public enum QuestionVerifiability: String, Sendable, Equatable, Codable {
    /// Stable, objective fact safe for active quiz rounds.
    case verified
    /// Objective fact that may change over time (e.g. records, populations) and needs periodic review.
    case timeSensitive
    /// Subjective or ambiguous statement — strictly excluded from active quiz selection.
    case grayZone
}

public struct QuizQuestion: Sendable, Equatable, Codable, Identifiable {
    public let id: Int
    public let text: String
    public let answer: Bool
    public let category: String
    /// Difficulty level: 1 (Easy), 2 (Medium), 3 (Hard).
    public let level: Int
    /// Concise 1-line factual explanation shown on the result screen (max ~120 chars).
    public let explanation: String?
    /// Editorial verifiability status; `.grayZone` questions are excluded by `QuestionBank`.
    public let verifiability: QuestionVerifiability
    /// `true` when the statement contains a negation (avoided during stretch rounds to prevent confusion).
    public let hasNegation: Bool

    public var correctSide: GazeSide {
        .side(forAnswer: answer)
    }

    public init(
        id: Int,
        text: String,
        answer: Bool,
        category: String,
        level: Int = 1,
        explanation: String? = nil,
        verifiability: QuestionVerifiability = .verified,
        hasNegation: Bool = false
    ) {
        self.id = id
        self.text = text
        self.answer = answer
        self.category = category
        self.level = level
        self.explanation = explanation
        self.verifiability = verifiability
        self.hasNegation = hasNegation
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decode(Int.self, forKey: .id)
        self.text = try c.decode(String.self, forKey: .text)
        self.answer = try c.decode(Bool.self, forKey: .answer)
        self.category = try c.decode(String.self, forKey: .category)
        self.level = try c.decodeIfPresent(Int.self, forKey: .level) ?? 1
        self.explanation = try c.decodeIfPresent(String.self, forKey: .explanation)
        self.verifiability = try c.decodeIfPresent(QuestionVerifiability.self, forKey: .verifiability) ?? .verified
        self.hasNegation = try c.decodeIfPresent(Bool.self, forKey: .hasNegation) ?? false
    }
}
