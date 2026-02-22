import Foundation

final class DeepLService: TranslationService {

    private let apiKey: String
    private let targetLanguage: String

    init(apiKey: String, targetLanguage: String) {
        self.apiKey = apiKey
        self.targetLanguage = targetLanguage
    }

    func translate(_ text: String) async throws -> String {
        guard !apiKey.isEmpty else { throw TranslationError.missingAPIKey }

        // Free keys end with :fx → use free endpoint; otherwise use pro endpoint
        let host = apiKey.hasSuffix(":fx") ? "api-free.deepl.com" : "api.deepl.com"
        let url = URL(string: "https://\(host)/v2/translate")!

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("DeepL-Auth-Key \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = [
            "text": [text],
            "target_lang": deeplLanguageCode(for: targetLanguage)
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw TranslationError.networkError(URLError(.badServerResponse))
        }

        guard httpResponse.statusCode == 200 else {
            let errorMessage = (try? JSONDecoder().decode(DeepLErrorResponse.self, from: data))?.message ?? "Unknown error"
            throw TranslationError.apiError(statusCode: httpResponse.statusCode, message: errorMessage)
        }

        let decoded = try JSONDecoder().decode(DeepLResponse.self, from: data)
        guard let translation = decoded.translations.first?.text, !translation.isEmpty else {
            throw TranslationError.emptyResponse
        }

        return translation.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func deeplLanguageCode(for language: String) -> String {
        switch language.lowercased() {
        case "chinese", "chinese (simplified)", "zh-cn", "zh_cn", "中文", "简体中文":
            return "ZH"
        case "chinese (traditional)", "zh-tw", "zh_tw", "繁體中文":
            return "ZH"
        case "japanese", "ja", "日本語":
            return "JA"
        case "korean", "ko", "한국어":
            return "KO"
        case "english", "en":
            return "EN-US"
        case "french", "fr":
            return "FR"
        case "german", "de":
            return "DE"
        case "spanish", "es":
            return "ES"
        default:
            return language.uppercased()
        }
    }
}

// MARK: - Response models

private struct DeepLResponse: Decodable {
    struct Translation: Decodable {
        let text: String
    }
    let translations: [Translation]
}

private struct DeepLErrorResponse: Decodable {
    let message: String
}
