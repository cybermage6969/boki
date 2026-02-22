import Foundation

final class ClaudeService: TranslationService {

    private let apiKey: String
    private let targetLanguage: String

    init(apiKey: String, targetLanguage: String) {
        self.apiKey = apiKey
        self.targetLanguage = targetLanguage
    }

    func translate(_ text: String) async throws -> String {
        guard !apiKey.isEmpty else { throw TranslationError.missingAPIKey }

        let url = URL(string: "https://api.anthropic.com/v1/messages")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = [
            "model": "claude-haiku-4-5",
            "max_tokens": 2000,
            "system": systemPrompt,
            "messages": [
                [
                    "role": "user",
                    "content": text
                ]
            ]
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw TranslationError.networkError(URLError(.badServerResponse))
        }

        guard httpResponse.statusCode == 200 else {
            let errorMessage = (try? JSONDecoder().decode(ClaudeErrorResponse.self, from: data))?.error.message ?? "Unknown error"
            throw TranslationError.apiError(statusCode: httpResponse.statusCode, message: errorMessage)
        }

        let decoded = try JSONDecoder().decode(ClaudeResponse.self, from: data)
        guard let result = decoded.content.first?.text, !result.isEmpty else {
            throw TranslationError.emptyResponse
        }

        return result.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var systemPrompt: String {
        """
        You are a professional translator. Translate the user's text into \(targetLanguage).
        Output only the translated text — no explanations, no extra formatting, no prefixes.
        Preserve the original paragraph structure and line breaks.
        """
    }
}

// MARK: - Response models

private struct ClaudeResponse: Decodable {
    struct Content: Decodable {
        let type: String
        let text: String
    }
    let content: [Content]
}

private struct ClaudeErrorResponse: Decodable {
    struct APIError: Decodable {
        let message: String
    }
    let error: APIError
}
