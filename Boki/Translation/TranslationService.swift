import Foundation

protocol TranslationService {
    func translate(_ text: String) async throws -> String
}

enum TranslationError: LocalizedError {
    case missingAPIKey
    case networkError(Error)
    case apiError(statusCode: Int, message: String)
    case decodingError(Error)
    case emptyResponse

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "API key is not configured."
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .apiError(let code, let msg):
            return "API error \(code): \(msg)"
        case .decodingError(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        case .emptyResponse:
            return "The API returned an empty translation."
        }
    }
}
