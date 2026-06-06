import SwiftUI
import SwiftData

struct FavoritesView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Recipe.createdAt, order: .reverse) private var recipes: [Recipe]
    @State private var searchText = ""
    @State private var selectedRecipe: Recipe?

    private var filteredRecipes: [Recipe] {
        if searchText.isEmpty {
            return recipes.filter { $0.isFavorite }
        }
        return recipes.filter { recipe in
            recipe.isFavorite &&
            recipe.title.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if filteredRecipes.isEmpty {
                    emptyState
                } else {
                    recipeList
                }
            }
            .background(AppTheme.backgroundPrimary)
            .navigationTitle("Favorites")
            .searchable(text: $searchText, prompt: "Search recipes")
            .sheet(item: $selectedRecipe) { recipe in
                RecipeDetailView(recipe: recipe)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(AppTheme.secondary.opacity(0.1))
                    .frame(width: 120, height: 120)

                Image(systemName: "heart.slash")
                    .font(.system(size: 50))
                    .foregroundStyle(AppTheme.secondary)
            }

            VStack(spacing: 8) {
                Text("No Saved Recipes")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(AppTheme.textPrimary)

                Text("Recipes you save will appear here")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppTheme.backgroundPrimary)
    }

    private var recipeList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(filteredRecipes) { recipe in
                    RecipeCard(recipe: recipe)
                        .onTapGesture {
                            selectedRecipe = recipe
                        }
                        .contextMenu {
                            ShareLink(item: RecipeSharingService.shareableText(for: recipe)) {
                                Label("Share Recipe", systemImage: "square.and.arrow.up")
                            }
                            
                            Button(role: .destructive) {
                                deleteRecipe(recipe)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                }
            }
            .padding()
        }
        .background(AppTheme.backgroundPrimary)
    }

    private func deleteRecipe(_ recipe: Recipe) {
        modelContext.delete(recipe)
    }
}

struct RecipeDetailView: View {
    @Environment(\.dismiss) private var dismiss
    let recipe: Recipe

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
                ToolbarItemGroup(placement: .topBarTrailing) {
                    ShareLink(item: RecipeSharingService.shareableText(for: recipe)) {
                        Image(systemName: "square.and.arrow.up")
                            .foregroundStyle(AppTheme.textSecondary)
                    }
                    
                    Button("Done") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .foregroundStyle(AppTheme.primary)
                }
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
            QuickInfoCard(icon: "clock.fill", title: "Prep", value: recipe.prepTime, color: AppTheme.primary)
            Rectangle()
                .fill(AppTheme.backgroundPrimary)
                .frame(width: 1, height: 50)
            QuickInfoCard(icon: "flame.fill", title: "Cook", value: recipe.cookTime, color: AppTheme.secondary)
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

            Text(tips)
                .font(.body)
                .foregroundStyle(AppTheme.textSecondary)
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
}

#Preview {
    FavoritesView()
        .modelContainer(for: Recipe.self, inMemory: true)
}
