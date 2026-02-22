import Foundation
import Security

enum KeychainHelper {

    static let deeplService  = "com.evan.boki.apikey.deepl"
    static let claudeService = "com.evan.boki.apikey.claude"
    static let googleService = "com.evan.boki.apikey.google"

    // MARK: - Save

    @discardableResult
    static func save(_ value: String, service: String) -> Bool {
        guard let data = value.data(using: .utf8) else { return false }

        // Delete any existing item first (ignore error if it doesn't exist)
        let deleteQuery: [String: Any] = [
            kSecClass as String:       kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: "apikey",
            kSecUseDataProtectionKeychain as String: true
        ]
        SecItemDelete(deleteQuery as CFDictionary)

        let addQuery: [String: Any] = [
            kSecClass as String:       kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: "apikey",
            kSecValueData as String:   data,
            kSecUseDataProtectionKeychain as String: true
        ]

        return SecItemAdd(addQuery as CFDictionary, nil) == errSecSuccess
    }

    // MARK: - Load

    static func load(service: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String:       kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: "apikey",
            kSecReturnData as String:  kCFBooleanTrue!,
            kSecMatchLimit as String:  kSecMatchLimitOne,
            kSecUseDataProtectionKeychain as String: true
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess,
              let data = result as? Data,
              let string = String(data: data, encoding: .utf8) else { return nil }
        return string
    }

    // MARK: - Delete

    @discardableResult
    static func delete(service: String) -> Bool {
        let query: [String: Any] = [
            kSecClass as String:       kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: "apikey",
            kSecUseDataProtectionKeychain as String: true
        ]
        return SecItemDelete(query as CFDictionary) == errSecSuccess
    }
}
