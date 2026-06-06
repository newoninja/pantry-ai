import SwiftUI

struct SubstitutionsView: View {
    @Environment(\.dismiss) private var dismiss
    let recipe: Recipe
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Ingredient Substitutions")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(AppTheme.textPrimary)
                        .padding(.horizontal)
                    
                    Text("Tap an ingredient to see substitution options")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.textSecondary)
                        .padding(.horizontal)
                    
                    ForEach(recipe.getIngredients(), id: \.item) { ingredient in
                        IngredientSubstitutionCard(ingredient: ingredient)
                    }
                }
                .padding(.vertical)
            }
            .background(AppTheme.backgroundPrimary)
            .navigationTitle("Substitutions")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .foregroundStyle(AppTheme.primary)
                }
            }
        }
    }
}

struct IngredientSubstitutionCard: View {
    let ingredient: RecipeIngredient
    @State private var showSubstitutions = false
    
    private var substitutions: [IngredientSubstitution] {
        SubstitutionService.getSubstitutions(for: ingredient.item)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                withAnimation {
                    showSubstitutions.toggle()
                }
            } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(ingredient.item)
                            .font(.headline)
                            .foregroundStyle(AppTheme.textPrimary)
                        Text("\(ingredient.amount) \(ingredient.unit)")
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.textSecondary)
                    }
                    
                    Spacer()
                    
                    Image(systemName: showSubstitutions ? "chevron.up" : "chevron.down")
                        .foregroundStyle(AppTheme.primary)
                }
                .padding()
                .background(AppTheme.backgroundCard)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            
            if showSubstitutions {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(substitutions) { substitution in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(substitution.substitute)
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundStyle(AppTheme.primary)
                                Spacer()
                                Text(substitution.ratio)
                                    .font(.caption)
                                    .foregroundStyle(AppTheme.textMuted)
                            }
                            
                            Text(substitution.notes)
                                .font(.caption)
                                .foregroundStyle(AppTheme.textSecondary)
                        }
                        .padding()
                        .background(AppTheme.primary.opacity(0.05))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding(.horizontal)
    }
}
