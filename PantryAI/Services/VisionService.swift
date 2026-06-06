import Foundation
import UIKit

struct VisionService {

    struct VisionRequest: Encodable {
        let messages: [Message]
        let model: String
        let temperature: Double

        struct Message: Encodable {
            let role: String
            let content: [ContentItem]
        }

        struct ContentItem: Encodable {
            let type: String
            let text: String?
            let image_url: ImageURL?

            init(text: String) {
                self.type = "text"
                self.text = text
                self.image_url = nil
            }

            init(imageBase64: String) {
                self.type = "image_url"
                self.text = nil
                self.image_url = ImageURL(url: "data:image/jpeg;base64,\(imageBase64)")
            }
        }

        struct ImageURL: Encodable {
            let url: String
        }
    }

    struct VisionResponse: Decodable {
        let choices: [Choice]

        struct Choice: Decodable {
            let message: ResponseMessage
        }

        struct ResponseMessage: Decodable {
            let content: String
        }
    }

    func detectIngredients(from image: UIImage) async throws -> [String] {
        guard let url = URL(string: Config.grokAPIURL) else {
            throw GrokAPIService.APIError.invalidURL
        }

        // Compress and convert image to base64
        guard let imageData = image.jpegData(compressionQuality: 0.7) else {
            throw GrokAPIService.APIError.invalidResponse
        }
        let base64Image = imageData.base64EncodedString()

        guard Config.hasAPIKey else {
            throw GrokAPIService.APIError.invalidAPIKey
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(Config.grokAPIKey)", forHTTPHeaderField: "Authorization")

        let visionRequest = VisionRequest(
            messages: [
                VisionRequest.Message(
                    role: "user",
                    content: [
                        VisionRequest.ContentItem(text: "List food ingredients as JSON array: [\"item1\",\"item2\"]"),
                        VisionRequest.ContentItem(imageBase64: base64Image)
                    ]
                )
            ],
            model: Config.grokVisionModel,
            temperature: 0.2  // Lower temperature for faster, more deterministic responses
        )

        request.httpBody = try JSONEncoder().encode(visionRequest)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw GrokAPIService.APIError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw GrokAPIService.APIError.httpError(httpResponse.statusCode)
        }

        let visionResponse = try JSONDecoder().decode(VisionResponse.self, from: data)

        guard let content = visionResponse.choices.first?.message.content else {
            throw GrokAPIService.APIError.invalidResponse
        }

        return parseIngredients(from: content)
    }

    private func parseIngredients(from response: String) -> [String] {
        // Clean up response and extract JSON array
        let cleaned = response
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        // Try to find JSON array in response
        if let startIndex = cleaned.firstIndex(of: "["),
           let endIndex = cleaned.lastIndex(of: "]") {
            let jsonString = String(cleaned[startIndex...endIndex])
            if let data = jsonString.data(using: .utf8),
               let ingredients = try? JSONDecoder().decode([String].self, from: data) {
                return ingredients.map { $0.capitalized }
            }
        }

        // Fallback: split by commas or newlines
        return cleaned
            .components(separatedBy: CharacterSet(charactersIn: ",\n"))
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .map { $0.capitalized }
    }
}
