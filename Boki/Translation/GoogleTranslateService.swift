import Foundation

final class GoogleTranslateService: TranslationService {

    private let apiKey: String
    private let targetLanguage: String

    init(apiKey: String, targetLanguage: String) {
        self.apiKey = apiKey
        self.targetLanguage = targetLanguage
    }

    func translate(_ text: String) async throws -> String {
        guard !apiKey.isEmpty else { throw TranslationError.missingAPIKey }

        let urlString = "https://translation.googleapis.com/language/translate/v2?key=\(apiKey)"
        guard let url = URL(string: urlString) else {
            throw TranslationError.networkError(URLError(.badURL))
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = [
            "q": text,
            "target": googleLanguageCode(for: targetLanguage),
            "format": "text"
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw TranslationError.networkError(URLError(.badServerResponse))
        }

        guard httpResponse.statusCode == 200 else {
            let errorMessage = (try? JSONDecoder().decode(GoogleErrorResponse.self, from: data))?.error.message ?? "Unknown error"
            throw TranslationError.apiError(statusCode: httpResponse.statusCode, message: errorMessage)
        }

        let decoded = try JSONDecoder().decode(GoogleTranslateResponse.self, from: data)
        guard let translation = decoded.data.translations.first?.translatedText, !translation.isEmpty else {
            throw TranslationError.emptyResponse
        }

        return translation.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func googleLanguageCode(for language: String) -> String {
        switch language.lowercased() {
        case "chinese", "chinese (simplified)", "中文", "简体中文":
            return "zh-CN"
        case "chinese (traditional)", "繁體中文":
            return "zh-TW"
        case "japanese", "日本語":
            return "ja"
        case "korean", "한국어":
            return "ko"
        case "english":
            return "en"
        case "french":
            return "fr"
        case "german":
            return "de"
        case "spanish":
            return "es"
        default:
            return language.lowercased()
        }
    }
}

// MARK: - Response models

private struct GoogleTranslateResponse: Decodable {
    struct Data: Decodable {
        struct Translation: Decodable {
            let translatedText: String
        }
        let translations: [Translation]
    }
    let data: Data
}

private struct GoogleErrorResponse: Decodable {
    struct APIError: Decodable {
        let message: String
    }
    let error: APIError
}
