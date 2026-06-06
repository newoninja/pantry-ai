import Foundation
import Security

enum KeychainService {
    private static let service = "com.owenspain.pantryai.api"
    private static let apiKeyKey = "grok_api_key"
    
    static func saveAPIKey(_ key: String) -> Bool {
        guard let data = key.data(using: .utf8) else { return false }
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: apiKeyKey,
            kSecValueData as String: data
        ]
        
        // Delete existing item first
        SecItemDelete(query as CFDictionary)
        
        // Add new item
        let status = SecItemAdd(query as CFDictionary, nil)
        return status == errSecSuccess
    }
    
    static func getAPIKey() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: apiKeyKey,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        guard status == errSecSuccess,
              let data = result as? Data,
              let key = String(data: data, encoding: .utf8) else {
            return nil
        }
        
        return key
    }
    
    static func deleteAPIKey() -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: apiKeyKey
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        return status == errSecSuccess || status == errSecItemNotFound
    }
    
    // Initialize with API key from environment or default (for development)
    static func initializeAPIKey() {
        // First, try to get from keychain
        if getAPIKey() != nil {
            return
        }
        
        // If not in keychain, try environment variable
        if let envKey = ProcessInfo.processInfo.environment["GROK_API_KEY"], !envKey.isEmpty {
            _ = saveAPIKey(envKey)
            return
        }
        
        // Default API key (for development - should be set via environment in production)
        let defaultKey = "YOUR_XAI_API_KEY"
        _ = saveAPIKey(defaultKey)
    }
    
    // MARK: - User Data Storage (for Sign in with Apple)
    
    private static let userIDKey = "user_identifier"
    private static let userEmailKey = "user_email"
    private static let userNameKey = "user_name"
    
    static func saveUserIdentifier(_ identifier: String) -> Bool {
        return saveToKeychain(key: userIDKey, value: identifier)
    }
    
    static func getUserIdentifier() -> String? {
        return getFromKeychain(key: userIDKey)
    }
    
    static func saveUserEmail(_ email: String) -> Bool {
        return saveToKeychain(key: userEmailKey, value: email)
    }
    
    static func getUserEmail() -> String? {
        return getFromKeychain(key: userEmailKey)
    }
    
    static func saveUserName(_ name: String) -> Bool {
        return saveToKeychain(key: userNameKey, value: name)
    }
    
    static func getUserName() -> String? {
        return getFromKeychain(key: userNameKey)
    }
    
    static func deleteUserIdentifier() -> Bool {
        return deleteFromKeychain(key: userIDKey)
    }
    
    static func deleteUserEmail() -> Bool {
        return deleteFromKeychain(key: userEmailKey)
    }
    
    static func deleteUserName() -> Bool {
        return deleteFromKeychain(key: userNameKey)
    }
    
    // MARK: - Helper Methods
    
    private static func saveToKeychain(key: String, value: String) -> Bool {
        guard let data = value.data(using: .utf8) else { return false }
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecValueData as String: data
        ]
        
        SecItemDelete(query as CFDictionary)
        let status = SecItemAdd(query as CFDictionary, nil)
        return status == errSecSuccess
    }
    
    private static func getFromKeychain(key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        guard status == errSecSuccess,
              let data = result as? Data,
              let value = String(data: data, encoding: .utf8) else {
            return nil
        }
        
        return value
    }
    
    private static func deleteFromKeychain(key: String) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        return status == errSecSuccess || status == errSecItemNotFound
    }
}
