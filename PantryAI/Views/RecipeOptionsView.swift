import SwiftUI
import SwiftData

struct RecipeOptionsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    let recipes: [Recipe]
    let onDismiss: () -> Void

    @State private var selectedRecipe: Recipe?
    @State private var savedRecipes: Set<UUID> = []

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    headerSection

                    LazyVStack(spacing: 16) {
                        ForEach(recipes) { recipe in
                            RecipeOptionCard(
                                recipe: recipe,
                                isSaved: savedRecipes.contains(recipe.id),
                                onSelect: {
                                    selectedRecipe = recipe
                                },
                                onBookmark: {
                                    toggleBookmark(recipe)
                                }
                            )
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .background(AppTheme.backgroundPrimary)
            .navigationTitle("Recipe Ideas")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        onDismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundStyle(AppTheme.textMuted)
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    if !savedRecipes.isEmpty {
                        Text("\(savedRecipes.count) saved")
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.primary)
                    }
                }
            }
            .sheet(item: $selectedRecipe) { recipe in
                RecipeDetailSheet(
                    recipe: recipe,
                    isSaved: savedRecipes.contains(recipe.id),
                    onBookmark: {
                        toggleBookmark(recipe)
                    }
                )
            }
        }
    }

    private var headerSection: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(AppTheme.primaryGradient)
                    .frame(width: 70, height: 70)
                    .shadow(color: AppTheme.primary.opacity(0.3), radius: 12, y: 6)

                Image(systemName: "sparkles")
                    .font(.system(size: 28, weight: .medium))
                    .foregroundStyle(.white)
            }

            VStack(spacing: 4) {
                Text("Here's what you can make!")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(AppTheme.textPrimary)

                Text("Tap to view details, bookmark to save")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
            }
        }
        .padding(.bottom, 8)
    }

    private func toggleBookmark(_ recipe: Recipe) {
        if savedRecipes.contains(recipe.id) {
            savedRecipes.remove(recipe.id)
            recipe.isFavorite = false
        } else {
            savedRecipes.insert(recipe.id)
            recipe.isFavorite = true
            modelContext.insert(recipe)
        }
    }
}

// MARK: - Recipe Option Card

struct RecipeOptionCard: View {
    let recipe: Recipe
    let isSaved: Bool
    let onSelect: () -> Void
    let onBookmark: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Header with title and bookmark
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(recipe.title)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundStyle(AppTheme.textPrimary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)

                    HStack(spacing: 12) {
                        Label(recipe.prepTime, systemImage: "clock.fill")
                            .foregroundStyle(AppTheme.primary)
                        Label(recipe.difficulty, systemImage: "chart.bar.fill")
                            .foregroundStyle(AppTheme.accent)
                    }
                    .font(.caption)
                }

                Spacer()

                Button(action: onBookmark) {
                    Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                        .font(.title2)
                        .foregroundStyle(isSaved ? AppTheme.secondary : AppTheme.textMuted)
                        .symbolEffect(.bounce, value: isSaved)
                }
            }

            // Nutrition badges
            HStack(spacing: 10) {
                NutritionBadge(value: "\(recipe.calories)", label: "cal", color: AppTheme.secondary)
                NutritionBadge(value: "\(recipe.protein)g", label: "protein", color: AppTheme.primary)
                NutritionBadge(value: "\(recipe.carbs)g", label: "carbs", color: AppTheme.accent)
                Spacer()
            }

            // View Recipe button
            Button(action: onSelect) {
                HStack {
                    Text("View Recipe")
                        .fontWeight(.medium)
                    Image(systemName: "arrow.right")
                }
                .font(.subheadline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(AppTheme.primaryGradient)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding(18)
        .background(AppTheme.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.06), radius: 12, y: 6)
    }
}

// MARK: - Recipe Detail Sheet

struct RecipeDetailSheet: View {
    @Environment(\.dismiss) private var dismiss
    let recipe: Recipe
    let isSaved: Bool
    let onBookmark: () -> Void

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
                        dismiss()
                    }
                    .foregroundStyle(AppTheme.textSecondary)
                }

                ToolbarItemGroup(placement: .topBarTrailing) {
                    ShareLink(item: RecipeSharingService.shareableText(for: recipe)) {
                        Image(systemName: "square.and.arrow.up")
                            .foregroundStyle(AppTheme.textSecondary)
                    }
                    
                    Button(action: onBookmark) {
                        Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                            .foregroundStyle(isSaved ? AppTheme.secondary : AppTheme.textSecondary)
                            .symbolEffect(.bounce, value: isSaved)
                    }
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
    RecipeOptionsView(
        recipes: [
            Recipe(
                title: "Garlic Butter Chicken",
                prepTime: "15 mins",
                cookTime: "25 mins",
                servings: 4,
                difficulty: "Easy",
                ingredients: [
                    RecipeIngredient(item: "Chicken breast", amount: "2", unit: "lbs")
                ],
                instructions: ["Season chicken", "Cook in butter"],
                calories: 450,
                protein: 35,
                carbs: 5,
                fat: 28
            ),
            Recipe(
                title: "Chicken Stir Fry",
                prepTime: "10 mins",
                cookTime: "15 mins",
                servings: 4,
                difficulty: "Easy",
                ingredients: [
                    RecipeIngredient(item: "Chicken breast", amount: "1", unit: "lb")
                ],
                instructions: ["Cut chicken", "Stir fry"],
                calories: 380,
                protein: 30,
                carbs: 25,
                fat: 12
            )
        ],
        onDismiss: {}
    )
    .modelContainer(for: Recipe.self, inMemory: true)
}
