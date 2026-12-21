import Foundation

/// Canonical quiz categories used across all supported languages.
public enum QuizCategory: String, CaseIterable, Sendable, Codable, Identifiable, Hashable {
    case science
    case history
    case nature
    case geography
    case bodyAndMyths
    case math

    public var id: String { rawValue }

    /// Default "Smart Trivia" selection (Curiosity Gap & Wellness focus; quick arithmetic is opt-in).
    public static let defaultTriviaSelection: Set<QuizCategory> = [
        .science, .history, .nature, .geography, .bodyAndMyths
    ]

    public var symbolName: String {
        switch self {
        case .science: return "atom"
        case .history: return "clock.arrow.circlepath"
        case .nature: return "leaf.fill"
        case .geography: return "globe.europe.africa.fill"
        case .bodyAndMyths: return "heart.text.square.fill"
        case .math: return "function"
        }
    }

    public func label(lang: AppLanguage) -> String {
        switch self {
        case .science: return L10n.t(.catScience, lang: lang)
        case .history: return L10n.t(.catHistory, lang: lang)
        case .nature: return L10n.t(.catNature, lang: lang)
        case .geography: return L10n.t(.catGeography, lang: lang)
        case .bodyAndMyths: return L10n.t(.catBodyAndMyths, lang: lang)
        case .math: return L10n.t(.catMath, lang: lang)
        }
    }

    /// Maps any localized JSON category string across all 13 bundled languages to a canonical category.
    public static func from(localizedName raw: String) -> QuizCategory {
        let lower = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        // Math & Logic
        if lower.contains("math") || lower.contains("matem") || lower.contains("mathe")
            || lower.contains("mathé") || lower.contains("数学") || lower.contains("수학")
            || lower.contains("الرياضيات") || lower.contains("logic") {
            return .math
        }

        // History & Culture
        if lower.contains("hist") || lower.contains("kult") || lower.contains("cult")
            || lower.contains("gesch") || lower.contains("stor") || lower.contains("歴史")
            || lower.contains("역사") || lower.contains("历史") || lower.contains("التاريخ") {
            return .history
        }

        // Geography
        if lower.contains("geo") || lower.contains("géo") || lower.contains("erd")
            || lower.contains("地理") || lower.contains("지리") || lower.contains("الجغرافيا") {
            return .geography
        }

        // Body, Ergonomics & Myths
        if lower.contains("mýt") || lower.contains("myt") || lower.contains("ergonom")
            || lower.contains("telo") || lower.contains("tělo") || lower.contains("mito")
            || lower.contains("mythe") || lower.contains("körper & mythen") || lower.contains("健康")
            || lower.contains("神話") || lower.contains("신체") || lower.contains("خرافات") {
            return .bodyAndMyths
        }

        // Nature & Body
        if lower.contains("natur") || lower.contains("prír") || lower.contains("přír")
            || lower.contains("przyr") || lower.contains("body") || lower.contains("自然")
            || lower.contains("자연") || lower.contains("الطبيعة") {
            return .nature
        }

        // Science (default fallback for scientific facts)
        if lower.contains("scien") || lower.contains("veda") || lower.contains("věda")
            || lower.contains("nauk") || lower.contains("wiss") || lower.contains("cien")
            || lower.contains("科学") || lower.contains("과학") || lower.contains("العلوم") {
            return .science
        }

        return .science
    }
}
