import SwiftUI
import SwiftData

struct EditRecipeView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Bindable var recipe: Recipe
    
    @State private var editedTitle: String
    @State private var editedPrepTime: String
    @State private var editedCookTime: String
    @State private var editedServings: Int
    @State private var editedDifficulty: String
    @State private var editedIngredients: [RecipeIngredient]
    @State private var editedInstructions: [String]
    @State private var editedTips: String
    @State private var newIngredientItem: String = ""
    @State private var newIngredientAmount: String = ""
    @State private var newIngredientUnit: String = ""
    @State private var newInstruction: String = ""
    
    init(recipe: Recipe) {
        self.recipe = recipe
        _editedTitle = State(initialValue: recipe.title)
        _editedPrepTime = State(initialValue: recipe.prepTime)
        _editedCookTime = State(initialValue: recipe.cookTime)
        _editedServings = State(initialValue: recipe.servings)
        _editedDifficulty = State(initialValue: recipe.difficulty)
        _editedIngredients = State(initialValue: recipe.getIngredients())
        _editedInstructions = State(initialValue: recipe.instructions)
        _editedTips = State(initialValue: recipe.tips ?? "")
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Basic Info") {
                    TextField("Title", text: $editedTitle)
                    TextField("Prep Time", text: $editedPrepTime)
                    TextField("Cook Time", text: $editedCookTime)
                    Stepper("Servings: \(editedServings)", value: $editedServings, in: 1...20)
                    TextField("Difficulty", text: $editedDifficulty)
                }
                
                Section("Ingredients") {
                    ForEach(Array(editedIngredients.enumerated()), id: \.element.item) { index, ingredient in
                        HStack {
                            TextField("Amount", text: Binding(
                                get: { ingredient.amount },
                                set: { editedIngredients[index].amount = $0 }
                            ))
                            .frame(width: 60)
                            
                            TextField("Unit", text: Binding(
                                get: { ingredient.unit },
                                set: { editedIngredients[index].unit = $0 }
                            ))
                            .frame(width: 60)
                            
                            TextField("Item", text: Binding(
                                get: { ingredient.item },
                                set: { editedIngredients[index].item = $0 }
                            ))
                            
                            Button {
                                editedIngredients.remove(at: index)
                            } label: {
                                Image(systemName: "trash")
                                    .foregroundStyle(.red)
                            }
                        }
                    }
                    
                    HStack {
                        TextField("Amount", text: $newIngredientAmount)
                            .frame(width: 60)
                        TextField("Unit", text: $newIngredientUnit)
                            .frame(width: 60)
                        TextField("Item", text: $newIngredientItem)
                        Button {
                            if !newIngredientItem.isEmpty {
                                editedIngredients.append(RecipeIngredient(
                                    item: newIngredientItem,
                                    amount: newIngredientAmount.isEmpty ? "1" : newIngredientAmount,
                                    unit: newIngredientUnit.isEmpty ? "cup" : newIngredientUnit
                                ))
                                newIngredientItem = ""
                                newIngredientAmount = ""
                                newIngredientUnit = ""
                            }
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .foregroundStyle(AppTheme.primary)
                        }
                    }
                }
                
                Section("Instructions") {
                    ForEach(Array(editedInstructions.enumerated()), id: \.offset) { index, instruction in
                        HStack {
                            Text("\(index + 1)")
                                .frame(width: 30)
                            TextField("Step", text: Binding(
                                get: { instruction },
                                set: { editedInstructions[index] = $0 }
                            ))
                            Button {
                                editedInstructions.remove(at: index)
                            } label: {
                                Image(systemName: "trash")
                                    .foregroundStyle(.red)
                            }
                        }
                    }
                    
                    HStack {
                        TextField("New step", text: $newInstruction)
                        Button {
                            if !newInstruction.isEmpty {
                                editedInstructions.append(newInstruction)
                                newInstruction = ""
                            }
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .foregroundStyle(AppTheme.primary)
                        }
                    }
                }
                
                Section("Tips") {
                    TextField("Optional tips", text: $editedTips, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("Edit Recipe")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveChanges()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
    
    private func saveChanges() {
        recipe.title = editedTitle
        recipe.prepTime = editedPrepTime
        recipe.cookTime = editedCookTime
        recipe.servings = editedServings
        recipe.difficulty = editedDifficulty
        recipe.updateIngredients(editedIngredients)
        recipe.instructions = editedInstructions
        recipe.tips = editedTips.isEmpty ? nil : editedTips
        dismiss()
    }
}
