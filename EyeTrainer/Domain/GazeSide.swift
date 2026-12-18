import SwiftUI

public enum GazeSide: String, CaseIterable, Sendable, Hashable, Identifiable, Codable {
    case left
    case right

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .left: return "Vľavo"
        case .right: return "Vpravo"
        }
    }

    public func answerLabel(lang: AppLanguage) -> String {
        switch self {
        case .left: return L10n.t(.no, lang: lang)
        case .right: return L10n.t(.yes, lang: lang)
        }
    }

    public var answerLabel: String {
        answerLabel(lang: .sk)
    }

    public var opposite: GazeSide {
        switch self {
        case .left: return .right
        case .right: return .left
        }
    }

    /// Sign in normalized horizontal coordinates (-1 left, +1 right).
    public var horizontalSign: Double {
        switch self {
        case .left: return -1.0
        case .right: return 1.0
        }
    }

    public static func side(forAnswer answer: Bool) -> GazeSide {
        answer ? .right : .left
    }
}
