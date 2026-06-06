import SwiftUI

struct IngredientChip: View {
    let name: String
    var color: Color = AppTheme.primary
    var isRemovable: Bool = false
    var onRemove: (() -> Void)?

    var body: some View {
        HStack(spacing: 6) {
            Text(name)
                .font(.subheadline)
                .fontWeight(.semibold)

            if isRemovable {
                Button {
                    onRemove?()
                } label: {
                    Image(systemName: "xmark")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.white.opacity(0.9))
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(color.gradient)
        .foregroundStyle(.white)
        .clipShape(Capsule())
        .shadow(color: color.opacity(0.3), radius: 4, y: 2)
    }
}

#Preview {
    VStack(spacing: 12) {
        IngredientChip(name: "Chicken", color: AppTheme.primary)
        IngredientChip(name: "Tomatoes", color: AppTheme.secondary, isRemovable: true, onRemove: { })
        IngredientChip(name: "Cheese", color: AppTheme.accent, isRemovable: true, onRemove: { })
    }
    .padding()
    .background(AppTheme.backgroundPrimary)
}
