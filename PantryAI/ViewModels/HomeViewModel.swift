import Foundation
import SwiftUI
import PhotosUI
import SwiftData

@Observable
class HomeViewModel {
    var ingredients: [String] = []
    var currentIngredient: String = ""
    var isGenerating: Bool = false
    var generatedRecipes: [Recipe] = []
    var errorMessage: String?
    var showError: Bool = false
    var showRecipeOptions: Bool = false
    var showPaywall: Bool = false

    // Photo scanning
    var selectedPhotoItem: PhotosPickerItem?
    var isAnalyzingPhoto: Bool = false
    var showCamera: Bool = false

    // Voice input
    var speechService = SpeechService()
    var showVoiceSheet: Bool = false

    // Subscription
    var subscriptionService = SubscriptionService.shared

    private let recipeGenerator = RecipeGenerator()
    private let visionService = VisionService()

    let commonIngredients = [
        "Chicken", "Beef", "Pork", "Salmon", "Shrimp",
        "Rice", "Pasta", "Bread", "Potatoes", "Quinoa",
        "Eggs", "Cheese", "Milk", "Butter", "Cream",
        "Tomatoes", "Onions", "Garlic", "Peppers", "Broccoli",
        "Carrots", "Spinach", "Mushrooms", "Lettuce", "Avocado"
    ]

    func addIngredient() {
        let trimmed = currentIngredient.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty && !ingredients.contains(where: { $0.lowercased() == trimmed.lowercased() }) {
            withAnimation(.spring(response: 0.3)) {
                ingredients.append(trimmed.capitalized)
            }
            currentIngredient = ""
        }
    }

    func addQuickIngredient(_ ingredient: String) {
        if !ingredients.contains(where: { $0.lowercased() == ingredient.lowercased() }) {
            withAnimation(.spring(response: 0.3)) {
                ingredients.append(ingredient)
            }
        }
    }

    func addIngredients(_ newIngredients: [String]) {
        for ingredient in newIngredients {
            if !ingredients.contains(where: { $0.lowercased() == ingredient.lowercased() }) {
                withAnimation(.spring(response: 0.3)) {
                    ingredients.append(ingredient.capitalized)
                }
            }
        }
    }

    func removeIngredient(_ ingredient: String) {
        withAnimation(.spring(response: 0.3)) {
            ingredients.removeAll { $0 == ingredient }
        }
    }

    func clearAll() {
        withAnimation(.spring(response: 0.3)) {
            ingredients.removeAll()
        }
    }

    // MARK: - Photo Analysis

    func processSelectedPhoto() async {
        guard let photoItem = selectedPhotoItem else { return }

        isAnalyzingPhoto = true

        do {
            guard let imageData = try await photoItem.loadTransferable(type: Data.self),
                  let uiImage = UIImage(data: imageData) else {
                throw GrokAPIService.APIError.invalidResponse
            }

            let detectedIngredients = try await visionService.detectIngredients(from: uiImage)

            await MainActor.run {
                self.addIngredients(detectedIngredients)
                self.isAnalyzingPhoto = false
                self.selectedPhotoItem = nil
            }
        } catch {
            await MainActor.run {
                self.errorMessage = "Failed to analyze photo: \(error.localizedDescription)"
                self.showError = true
                self.isAnalyzingPhoto = false
                self.selectedPhotoItem = nil
            }
        }
    }

    func processImage(_ image: UIImage) async {
        isAnalyzingPhoto = true

        do {
            let detectedIngredients = try await visionService.detectIngredients(from: image)

            await MainActor.run {
                self.addIngredients(detectedIngredients)
                self.isAnalyzingPhoto = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = "Failed to analyze photo: \(error.localizedDescription)"
                self.showError = true
                self.isAnalyzingPhoto = false
            }
        }
    }

    // MARK: - Voice Input

    func startVoiceInput() async {
        let authorized = await speechService.requestPermission()
        if authorized {
            await MainActor.run {
                speechService.transcript = ""
                showVoiceSheet = true
                speechService.startListening()
            }
        } else {
            await MainActor.run {
                errorMessage = "Microphone permission required for voice input"
                showError = true
            }
        }
    }

    func processVoiceInput() {
        let parsed = speechService.parseIngredients(from: speechService.transcript)
        addIngredients(parsed)
        speechService.stopListening()
        showVoiceSheet = false
    }

    // MARK: - Recipe Generation

    func generateRecipes(preferences: UserPreferences?, usageTracker: UsageTracker?) async {
        guard !ingredients.isEmpty else {
            errorMessage = "Please add at least one ingredient"
            showError = true
            return
        }
        
        // Check API key
        guard Config.hasAPIKey else {
            await MainActor.run {
                self.errorMessage = "API key not configured. Please set GROK_API_KEY environment variable."
                self.showError = true
            }
            return
        }

        // Check if user can generate (capture values before async)
        let isSubscribed = subscriptionService.isSubscribed
        let canGenerate = usageTracker?.canGenerate(isSubscribed: isSubscribed) ?? true

        if !canGenerate {
            await MainActor.run {
                self.showPaywall = true
            }
            return
        }

        isGenerating = true
        errorMessage = nil

        do {
            let recipes = try await recipeGenerator.generateRecipes(
                ingredients: ingredients,
                preferences: preferences,
                count: 4
            )
            
            // Capture values before MainActor
            let recipesCopy = recipes
            let tracker = usageTracker
            
            // Increment usage on MainActor before updating UI
            await MainActor.run {
                tracker?.incrementUsage()
                self.generatedRecipes = recipesCopy
                self.showRecipeOptions = true
                self.isGenerating = false
            }
        } catch let error as GrokAPIService.APIError {
            await MainActor.run {
                // Provide user-friendly error messages
                switch error {
                case .invalidAPIKey:
                    self.errorMessage = "API key is invalid. Please check your configuration."
                case .rateLimitExceeded:
                    self.errorMessage = "Rate limit exceeded. Please try again in a few moments."
                case .serverUnavailable:
                    self.errorMessage = "Service temporarily unavailable. Please try again later."
                case .networkError(let networkError):
                    self.errorMessage = "Network error: \(networkError.localizedDescription). Please check your connection."
                default:
                    self.errorMessage = error.localizedDescription
                }
                self.showError = true
                self.isGenerating = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = "An unexpected error occurred: \(error.localizedDescription)"
                self.showError = true
                self.isGenerating = false
            }
        }
    }

    func getRemainingGenerations(usageTracker: UsageTracker?) -> Int {
        if subscriptionService.isSubscribed {
            return -1 // Unlimited
        }
        return usageTracker?.remainingFreeGenerations ?? UsageTracker.freeMonthlyLimit
    }

    func dismissRecipeOptions() {
        showRecipeOptions = false
        generatedRecipes = []
    }
}
