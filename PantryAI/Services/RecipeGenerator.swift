import Foundation

struct RecipeGenerator {
    private let apiService = GrokAPIService()

    struct GeneratedRecipe: Decodable {
        let title: String
        let prepTime: String
        let cookTime: String
        let servings: Int
        let difficulty: String
        let ingredients: [IngredientItem]
        let instructions: [String]
        let nutrition: Nutrition
        let tips: String?

        struct IngredientItem: Decodable {
            let item: String
            let amount: String
            let unit: String
        }

        struct Nutrition: Decodable {
            let calories: Int
            let protein: Int
            let carbs: Int
            let fat: Int
        }
    }

    struct GeneratedRecipes: Decodable {
        let recipes: [GeneratedRecipe]
    }

    func generateRecipes(
        ingredients: [String],
        preferences: UserPreferences?,
        count: Int = 4
    ) async throws -> [Recipe] {
        let prompt = buildMultiplePrompt(ingredients: ingredients, preferences: preferences, count: count)
        let response = try await apiService.sendMessage(prompt)
        return try parseMultipleResponse(response)
    }

    // Keep single recipe generation for regenerate functionality
    func generateRecipe(
        ingredients: [String],
        preferences: UserPreferences?
    ) async throws -> Recipe {
        let recipes = try await generateRecipes(ingredients: ingredients, preferences: preferences, count: 1)
        guard let first = recipes.first else {
            throw GrokAPIService.APIError.invalidResponse
        }
        return first
    }

    private func buildMultiplePrompt(ingredients: [String], preferences: UserPreferences?, count: Int) -> String {
        // Optimized, concise prompt for faster generation
        var prompt = "Generate \(count) recipes using: \(ingredients.joined(separator: ", "))"

        if let prefs = preferences {
            if prefs.getDietType() != .none {
                prompt += ". Diet: \(prefs.getDietType().rawValue)"
            }
            if !prefs.getAllergies().isEmpty {
                prompt += ". Avoid: \(prefs.getAllergies().map { $0.rawValue }.joined(separator: ", "))"
            }
            if prefs.getCuisinePreference() != .any {
                prompt += ". Cuisine: \(prefs.getCuisinePreference().rawValue)"
            }
            if let minCal = prefs.calorieMin, let maxCal = prefs.calorieMax {
                prompt += ". Calories: \(minCal)-\(maxCal)"
            }
        }

        prompt += """
        
        JSON only (keep instructions brief, 3-5 steps max):
        {"recipes":[{"title":"Name","prepTime":"X mins","cookTime":"X mins","servings":4,"difficulty":"Easy","ingredients":[{"item":"name","amount":"2","unit":"cups"}],"instructions":["step1","step2"],"nutrition":{"calories":450,"protein":35,"carbs":20,"fat":15},"tips":"optional"}]}
        """

        return prompt
    }

    private func parseMultipleResponse(_ response: String) throws -> [Recipe] {
        let cleanedResponse = response
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard let data = cleanedResponse.data(using: .utf8) else {
            throw GrokAPIService.APIError.decodingError("Failed to convert response to data")
        }

        let generated = try JSONDecoder().decode(GeneratedRecipes.self, from: data)

        return generated.recipes.map { recipe in
            let recipeIngredients = recipe.ingredients.map { ing in
                RecipeIngredient(item: ing.item, amount: ing.amount, unit: ing.unit)
            }

            return Recipe(
                title: recipe.title,
                prepTime: recipe.prepTime,
                cookTime: recipe.cookTime,
                servings: recipe.servings,
                difficulty: recipe.difficulty,
                ingredients: recipeIngredients,
                instructions: recipe.instructions,
                calories: recipe.nutrition.calories,
                protein: recipe.nutrition.protein,
                carbs: recipe.nutrition.carbs,
                fat: recipe.nutrition.fat,
                tips: recipe.tips
            )
        }
    }
}
