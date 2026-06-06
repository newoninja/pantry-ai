import Foundation

struct RecipeScalingService {
    static func scaleRecipe(_ recipe: Recipe, to servings: Int) -> Recipe {
        guard servings > 0, recipe.servings > 0 else { return recipe }
        
        let scaleFactor = Double(servings) / Double(recipe.servings)
        
        let scaledIngredients = recipe.getIngredients().map { ingredient in
            let scaledAmount = scaleAmount(ingredient.amount, by: scaleFactor)
            return RecipeIngredient(
                item: ingredient.item,
                amount: scaledAmount,
                unit: ingredient.unit
            )
        }
        
        let scaledCalories = Int(Double(recipe.calories) * scaleFactor)
        let scaledProtein = Int(Double(recipe.protein) * scaleFactor)
        let scaledCarbs = Int(Double(recipe.carbs) * scaleFactor)
        let scaledFat = Int(Double(recipe.fat) * scaleFactor)
        
        return Recipe(
            id: recipe.id,
            title: recipe.title,
            prepTime: recipe.prepTime,
            cookTime: recipe.cookTime,
            servings: servings,
            difficulty: recipe.difficulty,
            ingredients: scaledIngredients,
            instructions: recipe.instructions,
            calories: scaledCalories,
            protein: scaledProtein,
            carbs: scaledCarbs,
            fat: scaledFat,
            tips: recipe.tips,
            isFavorite: recipe.isFavorite,
            createdAt: recipe.createdAt
        )
    }
    
    private static func scaleAmount(_ amount: String, by factor: Double) -> String {
        // Try to parse as number
        if let number = Double(amount) {
            let scaled = number * factor
            // Format nicely
            if scaled.truncatingRemainder(dividingBy: 1) == 0 {
                return String(format: "%.0f", scaled)
            } else if scaled < 1 {
                return String(format: "%.2f", scaled)
            } else {
                return String(format: "%.1f", scaled)
            }
        }
        
        // Handle fractions
        if amount.contains("/") {
            let parts = amount.split(separator: "/")
            if parts.count == 2,
               let numerator = Double(parts[0]),
               let denominator = Double(parts[1]) {
                let fraction = numerator / denominator
                let scaled = fraction * factor
                if scaled.truncatingRemainder(dividingBy: 1) == 0 {
                    return String(format: "%.0f", scaled)
                } else if scaled < 1 {
                    return String(format: "%.2f", scaled)
                } else {
                    return String(format: "%.1f", scaled)
                }
            }
        }
        
        // If we can't parse, return original
        return amount
    }
}
