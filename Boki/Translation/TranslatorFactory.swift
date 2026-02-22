import Foundation

enum TranslatorFactory {

    static func makeTranslator() -> TranslationService {
        let settings = AppSettings.shared
        let targetLanguage = settings.targetLanguage

        switch settings.translationProvider {
        case .deepl:
            let key = KeychainHelper.load(service: KeychainHelper.deeplService) ?? ""
            return DeepLService(apiKey: key, targetLanguage: targetLanguage)
        case .claude:
            let key = KeychainHelper.load(service: KeychainHelper.claudeService) ?? ""
            return ClaudeService(apiKey: key, targetLanguage: targetLanguage)
        case .google:
            let key = KeychainHelper.load(service: KeychainHelper.googleService) ?? ""
            return GoogleTranslateService(apiKey: key, targetLanguage: targetLanguage)
        }
    }
}
