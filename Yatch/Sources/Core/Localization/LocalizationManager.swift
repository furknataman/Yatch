import SwiftUI

// MARK: - Localization Manager

/// Manages the app's active language, persisting the user's choice via `@AppStorage`.
/// When the user changes language, the app re-renders because `activeLanguage` is published
/// through the environment.
@Observable
final class LocalizationManager {

    // MARK: - Supported Languages

    enum Language: String, CaseIterable, Identifiable {
        case en    = "en"
        case tr    = "tr"
        case de    = "de"
        case fr    = "fr"
        case es    = "es"
        case it    = "it"
        case pt    = "pt-PT"
        case nl    = "nl"
        case el    = "el"
        case hr    = "hr"
        case ar    = "ar"
        case ru    = "ru"
        case ja    = "ja"

        var id: String { rawValue }

        var displayName: String {
            switch self {
            case .en: return "English"
            case .tr: return "Turkce"
            case .de: return "Deutsch"
            case .fr: return "Francais"
            case .es: return "Espanol"
            case .it: return "Italiano"
            case .pt: return "Portugues"
            case .nl: return "Nederlands"
            case .el: return "Ellinika"
            case .hr: return "Hrvatski"
            case .ar: return "العربية"
            case .ru: return "Русский"
            case .ja: return "日本語"
            }
        }

        var flag: String {
            switch self {
            case .en: return "🇬🇧"
            case .tr: return "🇹🇷"
            case .de: return "🇩🇪"
            case .fr: return "🇫🇷"
            case .es: return "🇪🇸"
            case .it: return "🇮🇹"
            case .pt: return "🇵🇹"
            case .nl: return "🇳🇱"
            case .el: return "🇬🇷"
            case .hr: return "🇭🇷"
            case .ar: return "🇸🇦"
            case .ru: return "🇷🇺"
            case .ja: return "🇯🇵"
            }
        }

        var isRTL: Bool { self == .ar }
    }

    // MARK: - State

    var activeLanguage: Language {
        didSet {
            UserDefaults.standard.set(activeLanguage.rawValue, forKey: "helm_language")
        }
    }

    var layoutDirection: LayoutDirection {
        activeLanguage.isRTL ? .rightToLeft : .leftToRight
    }

    // MARK: - Init

    init() {
        let saved = UserDefaults.standard.string(forKey: "helm_language") ?? "en"
        self.activeLanguage = Language(rawValue: saved) ?? .en
    }

    // MARK: - Methods

    func setLanguage(_ language: Language) {
        activeLanguage = language
    }
}

// MARK: - Environment Key

private struct LocalizationManagerKey: EnvironmentKey {
    static let defaultValue = LocalizationManager()
}

extension EnvironmentValues {
    var localizationManager: LocalizationManager {
        get { self[LocalizationManagerKey.self] }
        set { self[LocalizationManagerKey.self] = newValue }
    }
}
