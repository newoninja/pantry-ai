import Foundation
import SwiftData

@Model
final class Recipe {
    var id: UUID
    var title: String
    var prepTime: String
    var cookTime: String
    var servings: Int
    var difficulty: String
    var ingredientsJSON: String
    var instructions: [String]
    var calories: Int
    var protein: Int
    var carbs: Int
    var fat: Int
    var tips: String?
    var isFavorite: Bool
    var createdAt: Date
    
    // Helper to get ingredients from JSON
    func getIngredients() -> [RecipeIngredient] {
        guard let data = ingredientsJSON.data(using: .utf8),
              let decoded = try? JSONDecoder().decode([RecipeIngredient].self, from: data) else {
            return []
        }
        return decoded
    }
    
    // Helper to update ingredients
    func updateIngredients(_ ingredients: [RecipeIngredient]) {
        if let encoded = try? JSONEncoder().encode(ingredients),
           let jsonString = String(data: encoded, encoding: .utf8) {
            ingredientsJSON = jsonString
        } else {
            ingredientsJSON = "[]"
        }
    }

    init(
        id: UUID = UUID(),
        title: String,
        prepTime: String,
        cookTime: String,
        servings: Int,
        difficulty: String,
        ingredients: [RecipeIngredient] = [],
        instructions: [String] = [],
        calories: Int = 0,
        protein: Int = 0,
        carbs: Int = 0,
        fat: Int = 0,
        tips: String? = nil,
        isFavorite: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.prepTime = prepTime
        self.cookTime = cookTime
        self.servings = servings
        self.difficulty = difficulty
        if let encoded = try? JSONEncoder().encode(ingredients),
           let jsonString = String(data: encoded, encoding: .utf8) {
            self.ingredientsJSON = jsonString
        } else {
            self.ingredientsJSON = "[]"
        }
        self.instructions = instructions
        self.calories = calories
        self.protein = protein
        self.carbs = carbs
        self.fat = fat
        self.tips = tips
        self.isFavorite = isFavorite
        self.createdAt = createdAt
    }
}

struct RecipeIngredient: Codable, Hashable {
    var item: String
    var amount: String
    var unit: String
}
