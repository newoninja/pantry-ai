import Foundation

struct ShoppingListService {
    static func generateShoppingList(
        recipe: Recipe,
        availableIngredients: [String]
    ) -> [ShoppingListItem] {
        let availableLower = availableIngredients.map { $0.lowercased() }
        
        return recipe.getIngredients().compactMap { ingredient in
            let itemLower = ingredient.item.lowercased()
            
            // Check if ingredient is available (fuzzy matching)
            let isAvailable = availableLower.contains { available in
                itemLower.contains(available) || available.contains(itemLower)
            }
            
            if !isAvailable {
                return ShoppingListItem(
                    item: ingredient.item,
                    amount: ingredient.amount,
                    unit: ingredient.unit,
                    category: categorizeIngredient(ingredient.item)
                )
            }
            return nil
        }
    }
    
    private static func categorizeIngredient(_ item: String) -> String {
        let lower = item.lowercased()
        
        if lower.contains("chicken") || lower.contains("beef") || lower.contains("pork") || 
           lower.contains("turkey") || lower.contains("lamb") {
            return "Meat"
        }
        if lower.contains("salmon") || lower.contains("tuna") || lower.contains("fish") || 
           lower.contains("shrimp") || lower.contains("crab") {
            return "Seafood"
        }
        if lower.contains("milk") || lower.contains("cheese") || lower.contains("yogurt") || 
           lower.contains("butter") || lower.contains("cream") {
            return "Dairy"
        }
        if lower.contains("tomato") || lower.contains("onion") || lower.contains("pepper") || 
           lower.contains("garlic") || lower.contains("carrot") || lower.contains("broccoli") {
            return "Vegetables"
        }
        if lower.contains("apple") || lower.contains("banana") || lower.contains("orange") || 
           lower.contains("berry") {
            return "Fruits"
        }
        if lower.contains("rice") || lower.contains("pasta") || lower.contains("bread") || 
           lower.contains("flour") {
            return "Grains"
        }
        if lower.contains("oil") || lower.contains("vinegar") || lower.contains("spice") || 
           lower.contains("salt") || lower.contains("pepper") {
            return "Pantry"
        }
        
        return "Other"
    }
}

struct ShoppingListItem: Identifiable, Hashable {
    let id = UUID()
    let item: String
    let amount: String
    let unit: String
    let category: String
}
