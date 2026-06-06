import Foundation

enum Config {
    static var grokAPIKey: String {
        // Try keychain first
        if let key = KeychainService.getAPIKey() {
            return key
        }
        
        // Fallback to environment variable (for development)
        if let envKey = ProcessInfo.processInfo.environment["GROK_API_KEY"], !envKey.isEmpty {
            return envKey
        }
        
        // This should never happen in production - API key should be set via environment variable
        // or through a settings screen. For now, return empty string which will cause API calls to fail
        // with a clear error message.
        return ""
    }
    
    static let grokAPIURL = "https://api.x.ai/v1/chat/completions"
    static let grokModel = "grok-4-fast"
    static let grokVisionModel = "grok-2-vision-latest"
    
    static var hasAPIKey: Bool {
        !grokAPIKey.isEmpty
    }
}
