import Foundation

struct GrokAPIService {

    struct ChatRequest: Encodable {
        let messages: [Message]
        let model: String
        let stream: Bool
        let temperature: Double

        struct Message: Encodable {
            let role: String
            let content: String
        }
    }

    struct ChatResponse: Decodable {
        let choices: [Choice]

        struct Choice: Decodable {
            let message: ResponseMessage
        }

        struct ResponseMessage: Decodable {
            let content: String
        }
    }

    enum APIError: Error, LocalizedError {
        case invalidURL
        case invalidResponse
        case httpError(Int)
        case decodingError(String)
        case networkError(Error)
        case invalidAPIKey
        case rateLimitExceeded
        case serverUnavailable

        var errorDescription: String? {
            switch self {
            case .invalidURL:
                return "Invalid API URL"
            case .invalidResponse:
                return "Invalid response from server"
            case .httpError(let code):
                if code == 429 {
                    return "Rate limit exceeded. Please try again later."
                } else if code >= 500 {
                    return "Server is temporarily unavailable. Please try again later."
                } else if code == 401 {
                    return "API authentication failed. Please check your API key."
                }
                return "Server error: \(code)"
            case .decodingError(let message):
                return "Failed to parse response: \(message)"
            case .networkError(let error):
                return "Network error: \(error.localizedDescription)"
            case .invalidAPIKey:
                return "API key not configured. Please set GROK_API_KEY environment variable."
            case .rateLimitExceeded:
                return "Rate limit exceeded. Please try again later."
            case .serverUnavailable:
                return "Server is temporarily unavailable. Please try again later."
            }
        }
    }

    func sendMessage(_ message: String) async throws -> String {
        guard Config.hasAPIKey else {
            throw APIError.invalidAPIKey
        }
        
        guard let url = URL(string: Config.grokAPIURL) else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(Config.grokAPIKey)", forHTTPHeaderField: "Authorization")

        let chatRequest = ChatRequest(
            messages: [
                ChatRequest.Message(role: "system", content: "Respond with valid JSON only. No markdown."),
                ChatRequest.Message(role: "user", content: message)
            ],
            model: Config.grokModel,
            stream: false,
            temperature: 0.3  // Lower temperature for faster, more deterministic responses
        )

        request.httpBody = try JSONEncoder().encode(chatRequest)

        // Retry logic for network errors
        let maxRetries = 3
        var lastError: Error?
        
        for attempt in 1...maxRetries {
            do {
                let (data, response) = try await URLSession.shared.data(for: request)

                guard let httpResponse = response as? HTTPURLResponse else {
                    throw APIError.invalidResponse
                }

                guard (200...299).contains(httpResponse.statusCode) else {
                    if httpResponse.statusCode == 429 {
                        throw APIError.rateLimitExceeded
                    } else if httpResponse.statusCode >= 500 {
                        throw APIError.serverUnavailable
                    } else if httpResponse.statusCode == 401 {
                        throw APIError.httpError(httpResponse.statusCode)
                    }
                    throw APIError.httpError(httpResponse.statusCode)
                }

                let chatResponse = try JSONDecoder().decode(ChatResponse.self, from: data)

                guard let content = chatResponse.choices.first?.message.content else {
                    throw APIError.invalidResponse
                }

                return content
            } catch let error as APIError {
                // Don't retry for client errors (4xx) except 429
                if case .httpError(let code) = error, (400...499).contains(code), code != 429 {
                    throw error
                }
                // Don't retry for invalid API key or decoding errors
                if case .invalidAPIKey = error, case .decodingError = error {
                    throw error
                }
                lastError = error
                
                // Exponential backoff for retries
                if attempt < maxRetries {
                    let delay = pow(2.0, Double(attempt)) // 2, 4, 8 seconds
                    try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
                    continue
                }
                throw error
            } catch let error as DecodingError {
                throw APIError.decodingError(error.localizedDescription)
            } catch {
                lastError = error
                
                // Retry network errors with exponential backoff
                if attempt < maxRetries {
                    let delay = pow(2.0, Double(attempt))
                    try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
                    continue
                }
                throw APIError.networkError(error)
            }
        }
        
        // Should never reach here, but handle it just in case
        throw lastError ?? APIError.networkError(NSError(domain: "Unknown", code: -1))
    }
}
