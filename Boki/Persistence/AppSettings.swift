import Foundation
import Combine

enum TranslationProvider: String, CaseIterable, Identifiable {
    case deepl  = "deepl"
    case claude = "claude"
    case google = "google"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .deepl:  return "DeepL"
        case .claude: return "Anthropic Claude (claude-haiku-4-5)"
        case .google: return "Google Translate"
        }
    }
}

final class AppSettings: ObservableObject {

    static let shared = AppSettings()

    @Published var translationProvider: TranslationProvider {
        didSet { UserDefaults.standard.set(translationProvider.rawValue, forKey: Keys.translationProvider) }
    }

    @Published var targetLanguage: String {
        didSet { UserDefaults.standard.set(targetLanguage, forKey: Keys.targetLanguage) }
    }

    private init() {
        let providerRaw = UserDefaults.standard.string(forKey: Keys.translationProvider) ?? TranslationProvider.deepl.rawValue
        self.translationProvider = TranslationProvider(rawValue: providerRaw) ?? .deepl
        self.targetLanguage = UserDefaults.standard.string(forKey: Keys.targetLanguage) ?? "Chinese"
    }

    private enum Keys {
        static let translationProvider = "translationProvider"
        static let targetLanguage      = "targetLanguage"
    }
}
