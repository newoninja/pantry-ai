import SwiftUI

struct ShoppingListView: View {
    @Environment(\.dismiss) private var dismiss
    let recipe: Recipe
    let availableIngredients: [String]
    
    private var shoppingList: [ShoppingListItem] {
        ShoppingListService.generateShoppingList(
            recipe: recipe,
            availableIngredients: availableIngredients
        )
    }
    
    private var groupedItems: [String: [ShoppingListItem]] {
        Dictionary(grouping: shoppingList) { $0.category }
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if shoppingList.isEmpty {
                        emptyState
                    } else {
                        ForEach(Array(groupedItems.keys.sorted()), id: \.self) { category in
                            categorySection(category: category, items: groupedItems[category] ?? [])
                        }
                    }
                }
                .padding()
            }
            .background(AppTheme.backgroundPrimary)
            .navigationTitle("Shopping List")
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
    
    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 60))
                .foregroundStyle(AppTheme.primaryLight)
            
            Text("You have all ingredients!")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(AppTheme.textPrimary)
            
            Text("No shopping needed for this recipe")
                .font(.subheadline)
                .foregroundStyle(AppTheme.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
    
    private func categorySection(category: String, items: [ShoppingListItem]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(category)
                .font(.headline)
                .foregroundStyle(AppTheme.textPrimary)
                .padding(.horizontal)
            
            VStack(spacing: 8) {
                ForEach(items) { item in
                    HStack {
                        Circle()
                            .fill(AppTheme.primary.opacity(0.2))
                            .frame(width: 8, height: 8)
                        
                        Text(item.item)
                            .font(.body)
                            .foregroundStyle(AppTheme.textPrimary)
                        
                        Spacer()
                        
                        Text("\(item.amount) \(item.unit)")
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.textSecondary)
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                    .background(AppTheme.backgroundCard)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
        }
    }
}
