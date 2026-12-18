import Foundation

public enum AppLanguage: String, CaseIterable, Sendable, Codable, Identifiable {
    case en = "en"
    case es = "es"
    case fr = "fr"
    case de = "de"
    case it = "it"
    case pt = "pt"
    case ja = "ja"
    case ko = "ko"
    case zhHans = "zh-Hans"
    case ar = "ar"
    case sk = "sk"
    case cs = "cs"
    case pl = "pl"

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .en: return "English"
        case .es: return "Español"
        case .fr: return "Français"
        case .de: return "Deutsch"
        case .it: return "Italiano"
        case .pt: return "Português"
        case .ja: return "日本語"
        case .ko: return "한국어"
        case .zhHans: return "简体中文"
        case .ar: return "العربية"
        case .sk: return "Slovenčina"
        case .cs: return "Čeština"
        case .pl: return "Polski"
        }
    }

    public var resourceName: String {
        "questions_\(rawValue)"
    }

    public static var systemDefault: AppLanguage {
        for preferred in Locale.preferredLanguages {
            let lower = preferred.lowercased()
            if lower.hasPrefix("zh") { return .zhHans }
            let code = String(lower.prefix(2))
            if let match = AppLanguage(rawValue: code) {
                return match
            }
        }
        return .en
    }
}
