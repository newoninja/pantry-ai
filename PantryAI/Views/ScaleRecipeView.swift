import SwiftUI

struct ScaleRecipeView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Bindable var recipe: Recipe
    
    @State private var targetServings: Int
    
    init(recipe: Recipe, scaledServings: Binding<Int>) {
        // Note: scaledServings binding is kept for API compatibility but not used
        // The recipe is modified directly via @Bindable
        self.recipe = recipe
        _targetServings = State(initialValue: recipe.servings)
    }
    
    private var scaledRecipe: Recipe {
        RecipeScalingService.scaleRecipe(recipe, to: targetServings)
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                VStack(spacing: 12) {
                    Text("Scale Recipe")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(AppTheme.textPrimary)
                    
                    Text("Current: \(recipe.servings) servings")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.textSecondary)
                }
                .padding(.top)
                
                VStack(spacing: 16) {
                    Stepper("Target Servings: \(targetServings)", value: $targetServings, in: 1...50)
                        .font(.headline)
                        .padding()
                        .background(AppTheme.backgroundCard)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    
                    if targetServings != recipe.servings {
                        ScrollView {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Scaled Ingredients")
                                    .font(.headline)
                                    .foregroundStyle(AppTheme.textPrimary)
                                
                                ForEach(Array(scaledRecipe.getIngredients().enumerated()), id: \.element.item) { index, ingredient in
                                    HStack {
                                        Circle()
                                            .fill(AppTheme.chipColor(for: index).gradient)
                                            .frame(width: 8, height: 8)
                                        
                                        Text(ingredient.item)
                                            .foregroundStyle(AppTheme.textPrimary)
                                        
                                        Spacer()
                                        
                                        Text("\(ingredient.amount) \(ingredient.unit)")
                                            .foregroundStyle(AppTheme.textSecondary)
                                    }
                                    .padding()
                                    .background(AppTheme.backgroundCard)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                }
                                
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Nutrition per Serving")
                                        .font(.headline)
                                        .foregroundStyle(AppTheme.textPrimary)
                                    
                                    HStack(spacing: 12) {
                                        NutritionBadge(value: "\(scaledRecipe.calories)", label: "cal", color: AppTheme.secondary)
                                        NutritionBadge(value: "\(scaledRecipe.protein)g", label: "protein", color: AppTheme.primary)
                                        NutritionBadge(value: "\(scaledRecipe.carbs)g", label: "carbs", color: AppTheme.accent)
                                        NutritionBadge(value: "\(scaledRecipe.fat)g", label: "fat", color: AppTheme.primaryLight)
                                    }
                                }
                            }
                            .padding()
                        }
                    }
                }
                .padding(.horizontal)
                
                Spacer()
                
                Button {
                    applyScaling()
                } label: {
                    Text("Apply Scaling")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(AppTheme.primaryGradient)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
            .background(AppTheme.backgroundPrimary)
            .navigationTitle("Scale Recipe")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundStyle(AppTheme.textSecondary)
                }
            }
        }
    }
    
    private func applyScaling() {
        let scaled = RecipeScalingService.scaleRecipe(recipe, to: targetServings)
        recipe.servings = scaled.servings
        recipe.updateIngredients(scaled.getIngredients())
        recipe.calories = scaled.calories
        recipe.protein = scaled.protein
        recipe.carbs = scaled.carbs
        recipe.fat = scaled.fat
        dismiss()
    }
}
