import Foundation

struct RecipeSharingService {
    static func shareableText(for recipe: Recipe) -> String {
        var text = """
        🍳 \(recipe.title)
        
        ⏱ Prep: \(recipe.prepTime) | 🔥 Cook: \(recipe.cookTime)
        👥 Servings: \(recipe.servings) | 📊 Difficulty: \(recipe.difficulty)
        
        📋 INGREDIENTS:
        """
        
        for ingredient in recipe.getIngredients() {
            text += "\n• \(ingredient.amount) \(ingredient.unit) \(ingredient.item)"
        }
        
        text += "\n\n📝 INSTRUCTIONS:\n"
        for (index, instruction) in recipe.instructions.enumerated() {
            text += "\n\(index + 1). \(instruction)"
        }
        
        text += "\n\n📊 NUTRITION (per serving):"
        text += "\n• Calories: \(recipe.calories) kcal"
        text += "\n• Protein: \(recipe.protein)g"
        text += "\n• Carbs: \(recipe.carbs)g"
        text += "\n• Fat: \(recipe.fat)g"
        
        if let tips = recipe.tips, !tips.isEmpty {
            text += "\n\n💡 TIPS:\n\(tips)"
        }
        
        text += "\n\n— Shared from PantryAI"
        return text
    }
    
    static func shareableJSON(for recipe: Recipe) -> Data? {
        let recipeDict: [String: Any] = [
            "title": recipe.title,
            "prepTime": recipe.prepTime,
            "cookTime": recipe.cookTime,
            "servings": recipe.servings,
            "difficulty": recipe.difficulty,
            "ingredients": recipe.getIngredients().map { [
                "item": $0.item,
                "amount": $0.amount,
                "unit": $0.unit
            ]},
            "instructions": recipe.instructions,
            "nutrition": [
                "calories": recipe.calories,
                "protein": recipe.protein,
                "carbs": recipe.carbs,
                "fat": recipe.fat
            ],
            "tips": recipe.tips ?? ""
        ]
        
        return try? JSONSerialization.data(withJSONObject: recipeDict, options: .prettyPrinted)
    }
    
    static func shareableURL(for recipe: Recipe) -> URL? {
        // Create a temporary file with the recipe data
        guard let jsonData = shareableJSON(for: recipe) else { return nil }
        
        let tempDir = FileManager.default.temporaryDirectory
        let fileName = "\(recipe.title.replacingOccurrences(of: " ", with: "_")).pantryai"
        let fileURL = tempDir.appendingPathComponent(fileName)
        
        do {
            try jsonData.write(to: fileURL)
            return fileURL
        } catch {
            return nil
        }
    }
}
