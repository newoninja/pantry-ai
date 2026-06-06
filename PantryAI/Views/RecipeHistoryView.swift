import SwiftUI
import SwiftData

struct RecipeHistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Recipe.createdAt, order: .reverse) private var allRecipes: [Recipe]
    @State private var searchText = ""
    @State private var selectedRecipe: Recipe?
    
    private var filteredRecipes: [Recipe] {
        if searchText.isEmpty {
            return allRecipes
        }
        return allRecipes.filter { recipe in
            recipe.title.localizedCaseInsensitiveContains(searchText) ||
            recipe.getIngredients().contains { $0.item.localizedCaseInsensitiveContains(searchText) }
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
            .navigationTitle("Recipe History")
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
                    .fill(AppTheme.primary.opacity(0.1))
                    .frame(width: 120, height: 120)
                
                Image(systemName: "clock.arrow.circlepath")
                    .font(.system(size: 50))
                    .foregroundStyle(AppTheme.primary)
            }
            
            VStack(spacing: 8) {
                Text("No Recipe History")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(AppTheme.textPrimary)
                
                Text("Generated recipes will appear here")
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
                    RecipeHistoryCard(recipe: recipe)
                        .onTapGesture {
                            selectedRecipe = recipe
                        }
                        .contextMenu {
                            ShareLink(item: RecipeSharingService.shareableText(for: recipe)) {
                                Label("Share Recipe", systemImage: "square.and.arrow.up")
                            }
                            
                            Button {
                                recipe.isFavorite.toggle()
                            } label: {
                                Label(
                                    recipe.isFavorite ? "Remove from Favorites" : "Add to Favorites",
                                    systemImage: recipe.isFavorite ? "heart.slash" : "heart"
                                )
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

struct RecipeHistoryCard: View {
    let recipe: Recipe
    
    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: recipe.createdAt)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(recipe.title)
                        .font(.headline)
                        .foregroundStyle(AppTheme.textPrimary)
                    
                    Text(formattedDate)
                        .font(.caption)
                        .foregroundStyle(AppTheme.textMuted)
                }
                
                Spacer()
                
                if recipe.isFavorite {
                    Image(systemName: "heart.fill")
                        .foregroundStyle(AppTheme.secondary)
                }
            }
            
            HStack(spacing: 12) {
                Label(recipe.prepTime, systemImage: "clock.fill")
                    .font(.caption)
                    .foregroundStyle(AppTheme.primary)
                
                Label(recipe.cookTime, systemImage: "flame.fill")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondary)
                
                Label("\(recipe.servings)", systemImage: "person.2.fill")
                    .font(.caption)
                    .foregroundStyle(AppTheme.accent)
            }
        }
        .padding()
        .background(AppTheme.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 8, y: 4)
    }
}
