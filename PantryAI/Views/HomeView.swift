import SwiftUI
import SwiftData
import PhotosUI

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var preferences: [UserPreferences]
    @Query private var usageTrackers: [UsageTracker]
    @State private var viewModel = HomeViewModel()

    private var userPreferences: UserPreferences? {
        preferences.first
    }

    private var usageTracker: UsageTracker {
        if let existing = usageTrackers.first {
            return existing
        }
        let tracker = UsageTracker()
        modelContext.insert(tracker)
        return tracker
    }

    private var remainingGenerations: Int {
        viewModel.getRemainingGenerations(usageTracker: usageTracker)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    headerSection
                    scanOptionsSection
                    ingredientInputSection
                    if !viewModel.ingredients.isEmpty {
                        selectedIngredientsSection
                    }
                    quickAddSection
                    generateButton
                }
                .padding()
            }
            .background(AppTheme.backgroundPrimary)
            .navigationTitle("PantryAI")
            .toolbarBackground(AppTheme.backgroundPrimary, for: .navigationBar)
            .fullScreenCover(isPresented: $viewModel.showRecipeOptions) {
                RecipeOptionsView(
                    recipes: viewModel.generatedRecipes,
                    onDismiss: {
                        viewModel.dismissRecipeOptions()
                    }
                )
            }
            .sheet(isPresented: $viewModel.showCamera) {
                CameraView { image in
                    viewModel.showCamera = false
                    if let image = image {
                        Task {
                            await viewModel.processImage(image)
                        }
                    }
                }
            }
            .sheet(isPresented: $viewModel.showVoiceSheet) {
                VoiceInputSheet(viewModel: viewModel)
            }
            .sheet(isPresented: $viewModel.showPaywall) {
                PaywallView()
            }
            .alert("Oops!", isPresented: $viewModel.showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(viewModel.errorMessage ?? "An unknown error occurred")
            }
            .onChange(of: viewModel.selectedPhotoItem) { _, newValue in
                if newValue != nil {
                    Task {
                        await viewModel.processSelectedPhoto()
                    }
                }
            }
            .overlay {
                if viewModel.isAnalyzingPhoto {
                    AnalyzingOverlay()
                }
            }
        }
    }

    private var headerSection: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(AppTheme.primaryGradient)
                    .frame(width: 100, height: 100)
                    .shadow(color: AppTheme.primary.opacity(0.3), radius: 20, y: 10)

                Image(systemName: "fork.knife")
                    .font(.system(size: 40, weight: .medium))
                    .foregroundStyle(.white)
            }

            VStack(spacing: 8) {
                Text("What's cooking today?")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundStyle(AppTheme.textPrimary)

                Text("Add your ingredients and let AI magic happen")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.top, 8)
    }

    private var scanOptionsSection: some View {
        HStack(spacing: 12) {
            ScanOptionButton(
                icon: "camera.fill",
                title: "Camera",
                gradient: AppTheme.primaryGradient
            ) {
                viewModel.showCamera = true
            }

            PhotosPicker(selection: $viewModel.selectedPhotoItem, matching: .images) {
                ScanOptionCard(
                    icon: "photo.fill",
                    title: "Photos",
                    gradient: AppTheme.secondaryGradient
                )
            }

            ScanOptionButton(
                icon: "mic.fill",
                title: "Voice",
                gradient: AppTheme.accentGradient
            ) {
                Task {
                    await viewModel.startVoiceInput()
                }
            }
        }
    }

    private var ingredientInputSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Add Ingredients")
                .font(.headline)
                .foregroundStyle(AppTheme.textPrimary)

            HStack(spacing: 12) {
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(AppTheme.textMuted)

                    TextField("Type an ingredient...", text: $viewModel.currentIngredient)
                        .textFieldStyle(.plain)
                        .foregroundStyle(AppTheme.textPrimary)
                        .onSubmit {
                            viewModel.addIngredient()
                        }
                }
                .padding(14)
                .background(AppTheme.backgroundCard)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(color: .black.opacity(0.04), radius: 8, y: 4)

                Button {
                    viewModel.addIngredient()
                } label: {
                    Image(systemName: "plus")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(width: 50, height: 50)
                        .background(AppTheme.primaryGradient)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .shadow(color: AppTheme.primary.opacity(0.3), radius: 8, y: 4)
                }
                .disabled(viewModel.currentIngredient.isEmpty)
                .opacity(viewModel.currentIngredient.isEmpty ? 0.6 : 1)
            }
        }
    }

    private var selectedIngredientsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "basket.fill")
                        .foregroundStyle(AppTheme.primary)
                    Text("Your Ingredients")
                        .font(.headline)
                        .foregroundStyle(AppTheme.textPrimary)
                }
                Spacer()
                Button {
                    viewModel.clearAll()
                } label: {
                    Text("Clear All")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondary)
                }
            }

            FlowLayout(spacing: 10) {
                ForEach(Array(viewModel.ingredients.enumerated()), id: \.element) { index, ingredient in
                    IngredientChip(
                        name: ingredient,
                        color: AppTheme.chipColor(for: index),
                        isRemovable: true,
                        onRemove: {
                            viewModel.removeIngredient(ingredient)
                        }
                    )
                }
            }
        }
        .padding(16)
        .background(AppTheme.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.04), radius: 12, y: 6)
    }

    private var quickAddSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 6) {
                Image(systemName: "bolt.fill")
                    .foregroundStyle(AppTheme.accent)
                Text("Quick Add")
                    .font(.headline)
                    .foregroundStyle(AppTheme.textPrimary)
            }

            FlowLayout(spacing: 8) {
                ForEach(viewModel.commonIngredients.filter { !viewModel.ingredients.contains($0) }.prefix(12), id: \.self) { ingredient in
                    Button {
                        viewModel.addQuickIngredient(ingredient)
                    } label: {
                        Text(ingredient)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(AppTheme.backgroundCard)
                            .foregroundStyle(AppTheme.textPrimary)
                            .clipShape(Capsule())
                            .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
                    }
                }
            }
        }
    }

    private var generateButton: some View {
        VStack(spacing: 8) {
            Button {
                Task {
                    await viewModel.generateRecipes(preferences: userPreferences, usageTracker: usageTracker)
                }
            } label: {
                HStack(spacing: 12) {
                    if viewModel.isGenerating {
                        ProgressView()
                            .tint(.white)
                        Text("Creating recipes...")
                            .fontWeight(.semibold)
                    } else {
                        Image(systemName: "sparkles")
                            .font(.title3)
                        Text("Generate 4 Recipe Ideas")
                            .fontWeight(.semibold)
                    }
                }
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(
                    viewModel.ingredients.isEmpty
                    ? AnyShapeStyle(Color.gray.opacity(0.4))
                    : AnyShapeStyle(AppTheme.primaryGradient)
                )
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .shadow(color: viewModel.ingredients.isEmpty ? .clear : AppTheme.primary.opacity(0.4), radius: 16, y: 8)
            }
            .disabled(viewModel.ingredients.isEmpty || viewModel.isGenerating)

            // Show remaining generations
            if remainingGenerations >= 0 {
                HStack(spacing: 4) {
                    Image(systemName: remainingGenerations == 0 ? "exclamationmark.triangle.fill" : "sparkle")
                        .font(.caption)
                    Text(remainingGenerations == 0
                         ? "No free generations left"
                         : "\(remainingGenerations) free generation\(remainingGenerations == 1 ? "" : "s") remaining")
                        .font(.caption)
                }
                .foregroundStyle(remainingGenerations == 0 ? AppTheme.secondary : AppTheme.textMuted)
            } else {
                HStack(spacing: 4) {
                    Image(systemName: "crown.fill")
                        .font(.caption)
                    Text("Premium - Unlimited")
                        .font(.caption)
                }
                .foregroundStyle(Color(hex: "FFD700"))
            }
            
            // API Key warning
            if !Config.hasAPIKey {
                HStack(spacing: 4) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.caption)
                    Text("API key not configured")
                        .font(.caption)
                }
                .foregroundStyle(AppTheme.secondary)
            }
        }
        .padding(.top, 8)
    }
}

// MARK: - Scan Option Components

struct ScanOptionButton: View {
    let icon: String
    let title: String
    let gradient: LinearGradient
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ScanOptionCard(icon: icon, title: title, gradient: gradient)
        }
    }
}

struct ScanOptionCard: View {
    let icon: String
    let title: String
    let gradient: LinearGradient

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(gradient)
                .clipShape(Circle())
                .shadow(color: .black.opacity(0.1), radius: 4, y: 2)

            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundStyle(AppTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(AppTheme.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 8, y: 4)
    }
}

// MARK: - Camera View

struct CameraView: UIViewControllerRepresentable {
    let onCapture: (UIImage?) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onCapture: onCapture)
    }

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let onCapture: (UIImage?) -> Void

        init(onCapture: @escaping (UIImage?) -> Void) {
            self.onCapture = onCapture
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            let image = info[.originalImage] as? UIImage
            onCapture(image)
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            onCapture(nil)
        }
    }
}

// MARK: - Voice Input Sheet

struct VoiceInputSheet: View {
    @Bindable var viewModel: HomeViewModel
    @State private var pulseAnimation = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 32) {
                Spacer()

                ZStack {
                    Circle()
                        .fill(AppTheme.accent.opacity(0.15))
                        .frame(width: 180, height: 180)
                        .scaleEffect(pulseAnimation ? 1.2 : 1.0)
                        .animation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true), value: pulseAnimation)

                    Circle()
                        .fill(AppTheme.accent.opacity(0.25))
                        .frame(width: 140, height: 140)
                        .scaleEffect(pulseAnimation ? 1.1 : 1.0)
                        .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: pulseAnimation)

                    Circle()
                        .fill(AppTheme.accentGradient)
                        .frame(width: 100, height: 100)
                        .shadow(color: AppTheme.accent.opacity(0.4), radius: 16, y: 8)

                    Image(systemName: viewModel.speechService.isListening ? "waveform" : "mic.fill")
                        .font(.system(size: 36, weight: .medium))
                        .foregroundStyle(.white)
                        .symbolEffect(.variableColor, isActive: viewModel.speechService.isListening)
                }

                Text(viewModel.speechService.isListening ? "Listening..." : "Tap to start")
                    .font(.title3)
                    .fontWeight(.medium)
                    .foregroundStyle(AppTheme.textSecondary)

                VStack(spacing: 8) {
                    Text(viewModel.speechService.transcript.isEmpty ? "Say your ingredients..." : viewModel.speechService.transcript)
                        .font(.title3)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(viewModel.speechService.transcript.isEmpty ? AppTheme.textMuted : AppTheme.textPrimary)
                }
                .padding(20)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 100)
                .background(AppTheme.backgroundPrimary)
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .padding(.horizontal)

                Spacer()

                HStack(spacing: 16) {
                    Button {
                        viewModel.speechService.stopListening()
                        viewModel.showVoiceSheet = false
                    } label: {
                        Text("Cancel")
                            .font(.headline)
                            .foregroundStyle(AppTheme.secondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(AppTheme.secondary.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }

                    Button {
                        viewModel.processVoiceInput()
                    } label: {
                        Text("Add")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                viewModel.speechService.transcript.isEmpty
                                ? AnyShapeStyle(Color.gray.opacity(0.4))
                                : AnyShapeStyle(AppTheme.primaryGradient)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .disabled(viewModel.speechService.transcript.isEmpty)
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
            .background(AppTheme.backgroundCard)
            .navigationTitle("Voice Input")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                pulseAnimation = true
            }
        }
    }
}

// MARK: - Analyzing Overlay

struct AnalyzingOverlay: View {
    @State private var rotation = 0.0

    var body: some View {
        ZStack {
            Color.black.opacity(0.3)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                ZStack {
                    Circle()
                        .stroke(AppTheme.primary.opacity(0.2), lineWidth: 4)
                        .frame(width: 70, height: 70)

                    Circle()
                        .trim(from: 0, to: 0.7)
                        .stroke(AppTheme.primaryGradient, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .frame(width: 70, height: 70)
                        .rotationEffect(.degrees(rotation))
                        .onAppear {
                            withAnimation(.linear(duration: 1).repeatForever(autoreverses: false)) {
                                rotation = 360
                            }
                        }

                    Image(systemName: "sparkle.magnifyingglass")
                        .font(.title2)
                        .foregroundStyle(AppTheme.primary)
                }

                VStack(spacing: 8) {
                    Text("Scanning ingredients...")
                        .font(.headline)
                        .foregroundStyle(AppTheme.textPrimary)

                    Text("AI is analyzing your photo")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.textSecondary)
                }
            }
            .padding(40)
            .background(AppTheme.backgroundCard)
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .shadow(color: .black.opacity(0.15), radius: 30, y: 15)
        }
    }
}

#Preview {
    HomeView()
        .modelContainer(for: [Recipe.self, UserPreferences.self], inMemory: true)
}
