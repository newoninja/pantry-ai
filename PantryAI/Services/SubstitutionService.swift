import Foundation

struct SubstitutionService {
    static func getSubstitutions(for ingredient: String) -> [IngredientSubstitution] {
        let lower = ingredient.lowercased()
        
        // Common substitutions database
        var substitutions: [IngredientSubstitution] = []
        
        // Dairy substitutions
        if lower.contains("milk") {
            substitutions.append(IngredientSubstitution(
                original: ingredient,
                substitute: "Almond milk or Oat milk",
                ratio: "1:1",
                notes: "Works well in most recipes"
            ))
            substitutions.append(IngredientSubstitution(
                original: ingredient,
                substitute: "Coconut milk",
                ratio: "1:1",
                notes: "Adds slight coconut flavor"
            ))
        }
        
        if lower.contains("butter") {
            substitutions.append(IngredientSubstitution(
                original: ingredient,
                substitute: "Coconut oil",
                ratio: "1:1",
                notes: "Melt before using"
            ))
            substitutions.append(IngredientSubstitution(
                original: ingredient,
                substitute: "Olive oil",
                ratio: "3/4 cup oil for 1 cup butter",
                notes: "For cooking, not baking"
            ))
        }
        
        if lower.contains("cheese") {
            substitutions.append(IngredientSubstitution(
                original: ingredient,
                substitute: "Nutritional yeast",
                ratio: "2-3 tbsp for 1/4 cup",
                notes: "For flavor, not texture"
            ))
        }
        
        // Flour substitutions
        if lower.contains("flour") && lower.contains("all-purpose") {
            substitutions.append(IngredientSubstitution(
                original: ingredient,
                substitute: "Whole wheat flour",
                ratio: "1:1",
                notes: "May need more liquid"
            ))
            substitutions.append(IngredientSubstitution(
                original: ingredient,
                substitute: "Almond flour",
                ratio: "1/4 cup less per cup",
                notes: "Gluten-free option"
            ))
        }
        
        // Egg substitutions
        if lower.contains("egg") {
            substitutions.append(IngredientSubstitution(
                original: ingredient,
                substitute: "Flax egg (1 tbsp ground flax + 3 tbsp water)",
                ratio: "1:1",
                notes: "Let sit 5 minutes before using"
            ))
            substitutions.append(IngredientSubstitution(
                original: ingredient,
                substitute: "Applesauce",
                ratio: "1/4 cup per egg",
                notes: "Adds moisture"
            ))
        }
        
        // Sugar substitutions
        if lower.contains("sugar") {
            substitutions.append(IngredientSubstitution(
                original: ingredient,
                substitute: "Honey",
                ratio: "3/4 cup for 1 cup sugar",
                notes: "Reduce liquid by 1/4 cup"
            ))
            substitutions.append(IngredientSubstitution(
                original: ingredient,
                substitute: "Maple syrup",
                ratio: "3/4 cup for 1 cup sugar",
                notes: "Reduce liquid by 3 tbsp"
            ))
        }
        
        // Meat substitutions
        if lower.contains("chicken") {
            substitutions.append(IngredientSubstitution(
                original: ingredient,
                substitute: "Tofu",
                ratio: "1:1",
                notes: "Press and marinate first"
            ))
            substitutions.append(IngredientSubstitution(
                original: ingredient,
                substitute: "Tempeh",
                ratio: "1:1",
                notes: "Great for stir-fries"
            ))
        }
        
        if lower.contains("beef") {
            substitutions.append(IngredientSubstitution(
                original: ingredient,
                substitute: "Mushrooms",
                ratio: "1:1",
                notes: "Portobello or cremini work best"
            ))
            substitutions.append(IngredientSubstitution(
                original: ingredient,
                substitute: "Lentils",
                ratio: "1 cup cooked for 1 lb",
                notes: "For ground beef recipes"
            ))
        }
        
        // If no specific substitutions found, return generic suggestions
        if substitutions.isEmpty {
            substitutions.append(IngredientSubstitution(
                original: ingredient,
                substitute: "Check online for specific substitutions",
                ratio: "Varies",
                notes: "Substitutions depend on recipe type"
            ))
        }
        
        return substitutions
    }
}

struct IngredientSubstitution: Identifiable {
    let id = UUID()
    let original: String
    let substitute: String
    let ratio: String
    let notes: String
}
