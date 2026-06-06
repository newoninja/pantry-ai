import SwiftUI

struct RecipeCard: View {
    let recipe: Recipe

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(recipe.title)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundStyle(AppTheme.textPrimary)
                        .lineLimit(2)

                    HStack(spacing: 12) {
                        Label(recipe.prepTime, systemImage: "clock.fill")
                            .foregroundStyle(AppTheme.primary)
                        Label(recipe.difficulty, systemImage: "chart.bar.fill")
                            .foregroundStyle(AppTheme.accent)
                    }
                    .font(.caption)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AppTheme.textMuted)
                    .padding(8)
                    .background(AppTheme.backgroundPrimary)
                    .clipShape(Circle())
            }

            HStack(spacing: 10) {
                NutritionBadge(value: "\(recipe.calories)", label: "cal", color: AppTheme.secondary)
                NutritionBadge(value: "\(recipe.protein)g", label: "protein", color: AppTheme.primary)
                NutritionBadge(value: "\(recipe.carbs)g", label: "carbs", color: AppTheme.accent)
            }
        }
        .padding(16)
        .background(AppTheme.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.05), radius: 10, y: 5)
    }
}

struct NutritionBadge: View {
    let value: String
    let label: String
    var color: Color = AppTheme.primary

    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.subheadline)
                .fontWeight(.bold)
                .foregroundStyle(color)
            Text(label)
                .font(.caption2)
                .foregroundStyle(AppTheme.textMuted)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(color.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

#Preview {
    RecipeCard(
        recipe: Recipe(
            title: "Garlic Butter Chicken with Roasted Vegetables",
            prepTime: "15 mins",
            cookTime: "25 mins",
            servings: 4,
            difficulty: "Easy",
            ingredients: [],
            instructions: [],
            calories: 450,
            protein: 35,
            carbs: 20,
            fat: 25
        )
    )
    .padding()
    .background(AppTheme.backgroundPrimary)
}
