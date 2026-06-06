import SwiftUI
import SwiftData

struct RecipeView: View {
    @Environment(\.modelContext) private var modelContext
    let recipe: Recipe
    @Binding var isPresented: Bool
    @State private var isSaved = false
    @State private var showEditSheet = false
    @State private var showShoppingList = false
    @State private var showSubstitutions = false
    @State private var showScaleSheet = false
    @State private var scaledServings: Int = 4
    // Available ingredients - can be passed from HomeView or left empty
    var availableIngredients: [String] = []

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    headerSection
                    quickInfoSection
                    nutritionSection
                    ingredientsSection
                    instructionsSection
                    if let tips = recipe.tips, !tips.isEmpty {
                        tipsSection(tips)
                    }
                }
                .padding()
            }
            .background(AppTheme.backgroundPrimary)
            .navigationTitle("Recipe")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") {
                        isPresented = false
                    }
                    .foregroundStyle(AppTheme.textSecondary)
                }

                ToolbarItemGroup(placement: .topBarTrailing) {
                    ShareLink(item: RecipeSharingService.shareableText(for: recipe)) {
                        Image(systemName: "square.and.arrow.up")
                            .foregroundStyle(AppTheme.textSecondary)
                    }
                    
                    Menu {
                        Button {
                            showEditSheet = true
                        } label: {
                            Label("Edit Recipe", systemImage: "pencil")
                        }
                        
                        Button {
                            showScaleSheet = true
                        } label: {
                            Label("Scale Servings", systemImage: "arrow.up.arrow.down")
                        }
                        
                        Button {
                            showShoppingList = true
                        } label: {
                            Label("Shopping List", systemImage: "cart")
                        }
                        
                        Button {
                            showSubstitutions = true
                        } label: {
                            Label("Substitutions", systemImage: "arrow.triangle.2.circlepath")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .foregroundStyle(AppTheme.textSecondary)
                    }
                    
                    Button {
                        saveRecipe()
                    } label: {
                        Image(systemName: isSaved ? "heart.fill" : "heart")
                            .foregroundStyle(isSaved ? AppTheme.secondary : AppTheme.textSecondary)
                            .symbolEffect(.bounce, value: isSaved)
                    }
                }
            }
            .sheet(isPresented: $showEditSheet) {
                EditRecipeView(recipe: recipe)
            }
            .sheet(isPresented: $showShoppingList) {
                ShoppingListView(recipe: recipe, availableIngredients: availableIngredients)
            }
            .sheet(isPresented: $showSubstitutions) {
                SubstitutionsView(recipe: recipe)
            }
            .sheet(isPresented: $showScaleSheet) {
                ScaleRecipeView(recipe: recipe, scaledServings: $scaledServings)
                    .environment(\.modelContext, modelContext)
            }
        }
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(recipe.title)
                .font(.title)
                .fontWeight(.bold)
                .foregroundStyle(AppTheme.textPrimary)

            HStack(spacing: 16) {
                Label(recipe.difficulty, systemImage: "chart.bar.fill")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(AppTheme.accent.gradient)
                    .clipShape(Capsule())

                Label("\(recipe.servings) servings", systemImage: "person.2.fill")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
            }
        }
    }

    private var quickInfoSection: some View {
        HStack(spacing: 0) {
            QuickInfoCard(
                icon: "clock.fill",
                title: "Prep",
                value: recipe.prepTime,
                color: AppTheme.primary
            )

            Rectangle()
                .fill(AppTheme.backgroundPrimary)
                .frame(width: 1, height: 50)

            QuickInfoCard(
                icon: "flame.fill",
                title: "Cook",
                value: recipe.cookTime,
                color: AppTheme.secondary
            )
        }
        .padding(20)
        .background(AppTheme.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.04), radius: 10, y: 5)
    }

    private var nutritionSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 6) {
                Image(systemName: "leaf.fill")
                    .foregroundStyle(AppTheme.primaryLight)
                Text("Nutrition per Serving")
                    .font(.headline)
                    .foregroundStyle(AppTheme.textPrimary)
            }

            HStack(spacing: 10) {
                NutritionCard(label: "Calories", value: "\(recipe.calories)", unit: "kcal", color: AppTheme.secondary)
                NutritionCard(label: "Protein", value: "\(recipe.protein)", unit: "g", color: AppTheme.primary)
                NutritionCard(label: "Carbs", value: "\(recipe.carbs)", unit: "g", color: AppTheme.accent)
                NutritionCard(label: "Fat", value: "\(recipe.fat)", unit: "g", color: AppTheme.primaryLight)
            }
        }
    }

    private var ingredientsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 6) {
                Image(systemName: "basket.fill")
                    .foregroundStyle(AppTheme.primary)
                Text("Ingredients")
                    .font(.headline)
                    .foregroundStyle(AppTheme.textPrimary)
            }

            VStack(alignment: .leading, spacing: 12) {
                ForEach(Array(recipe.getIngredients().enumerated()), id: \.element.item) { index, ingredient in
                    HStack(spacing: 12) {
                        Circle()
                            .fill(AppTheme.chipColor(for: index).gradient)
                            .frame(width: 10, height: 10)
                        Text("\(ingredient.amount) \(ingredient.unit)")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundStyle(AppTheme.textPrimary)
                        Text(ingredient.item)
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.textSecondary)
                        Spacer()
                    }
                }
            }
            .padding(18)
            .background(AppTheme.backgroundCard)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .shadow(color: .black.opacity(0.04), radius: 10, y: 5)
        }
    }

    private var instructionsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 6) {
                Image(systemName: "list.number")
                    .foregroundStyle(AppTheme.accent)
                Text("Instructions")
                    .font(.headline)
                    .foregroundStyle(AppTheme.textPrimary)
            }

            VStack(alignment: .leading, spacing: 20) {
                ForEach(Array(recipe.instructions.enumerated()), id: \.offset) { index, step in
                    HStack(alignment: .top, spacing: 14) {
                        Text("\(index + 1)")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(width: 32, height: 32)
                            .background(AppTheme.primaryGradient)
                            .clipShape(Circle())
                            .shadow(color: AppTheme.primary.opacity(0.3), radius: 4, y: 2)

                        Text(step)
                            .font(.body)
                            .foregroundStyle(AppTheme.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .padding(18)
            .background(AppTheme.backgroundCard)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .shadow(color: .black.opacity(0.04), radius: 10, y: 5)
        }
    }

    private func tipsSection(_ tips: String) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 6) {
                Image(systemName: "lightbulb.fill")
                    .foregroundStyle(.yellow)
                Text("Chef's Tips")
                    .font(.headline)
                    .foregroundStyle(AppTheme.textPrimary)
            }

            HStack(alignment: .top, spacing: 12) {
                Text(tips)
                    .font(.body)
                    .foregroundStyle(AppTheme.textSecondary)
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                LinearGradient(
                    colors: [Color.yellow.opacity(0.1), Color.orange.opacity(0.05)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 20))
        }
    }

    private func saveRecipe() {
        recipe.isFavorite = true
        modelContext.insert(recipe)
        isSaved = true
    }
}

struct QuickInfoCard: View {
    let icon: String
    let title: String
    let value: String
    var color: Color = AppTheme.primary

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
            Text(title)
                .font(.caption)
                .foregroundStyle(AppTheme.textMuted)
            Text(value)
                .font(.subheadline)
                .fontWeight(.bold)
                .foregroundStyle(AppTheme.textPrimary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct NutritionCard: View {
    let label: String
    let value: String
    let unit: String
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundStyle(color)
            Text(unit)
                .font(.caption2)
                .foregroundStyle(AppTheme.textMuted)
            Text(label)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundStyle(AppTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(color.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

#Preview {
    RecipeView(
        recipe: Recipe(
            title: "Garlic Butter Chicken",
            prepTime: "15 mins",
            cookTime: "25 mins",
            servings: 4,
            difficulty: "Easy",
            ingredients: [
                RecipeIngredient(item: "Chicken breast", amount: "2", unit: "lbs"),
                RecipeIngredient(item: "Garlic", amount: "4", unit: "cloves"),
                RecipeIngredient(item: "Butter", amount: "3", unit: "tbsp")
            ],
            instructions: [
                "Season chicken with salt and pepper",
                "Melt butter in a pan over medium heat",
                "Cook chicken until golden brown"
            ],
            calories: 450,
            protein: 35,
            carbs: 5,
            fat: 28,
            tips: "Let the chicken rest for 5 minutes before slicing"
        ),
        isPresented: .constant(true)
    )
    .modelContainer(for: Recipe.self, inMemory: true)
}
