import SwiftUI
import SwiftData
import AuthenticationServices

struct PreferencesView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var preferences: [UserPreferences]
    @Query private var usageTrackers: [UsageTracker]

    @State private var selectedDiet: DietType = .none
    @State private var selectedAllergies: Set<Allergy> = []
    @State private var selectedCuisine: CuisineType = .any
    @State private var calorieMin: String = ""
    @State private var calorieMax: String = ""
    @State private var hasLoaded = false
    @State private var showPaywall = false
    @State private var subscriptionService = SubscriptionService.shared
    @State private var appearanceManager = AppearanceManager.shared
    @State private var signInService = SignInWithAppleService.shared
    @State private var selectedAppearance: AppearanceMode = .system

    private var usageTracker: UsageTracker? {
        usageTrackers.first
    }

    private var userPreferences: UserPreferences {
        if let existing = preferences.first {
            return existing
        }
        let newPrefs = UserPreferences()
        modelContext.insert(newPrefs)
        return newPrefs
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    headerSection
                    accountSection
                    appearanceSection
                    subscriptionSection
                    dietSection
                    allergiesSection
                    cuisineSection
                    calorieSection
                }
                .padding()
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
            .background(AppTheme.backgroundPrimary)
            .navigationTitle("Settings")
            .onAppear {
                loadPreferences()
            }
            .onChange(of: selectedDiet) { _, _ in savePreferences() }
            .onChange(of: selectedAllergies) { _, _ in savePreferences() }
            .onChange(of: selectedCuisine) { _, _ in savePreferences() }
            .onChange(of: calorieMin) { _, _ in savePreferences() }
            .onChange(of: calorieMax) { _, _ in savePreferences() }
            .onChange(of: selectedAppearance) { _, newValue in
                appearanceManager.setAppearance(newValue)
                savePreferences()
            }
            .onAppear {
                signInService.checkSignInStatus()
            }
        }
    }

    private var headerSection: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(AppTheme.accentGradient)
                    .frame(width: 80, height: 80)
                    .shadow(color: AppTheme.accent.opacity(0.3), radius: 15, y: 8)

                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 32, weight: .medium))
                    .foregroundStyle(.white)
            }

            VStack(spacing: 4) {
                Text("Customize Your Experience")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundStyle(AppTheme.textPrimary)

                Text("Recipes will be tailored to your preferences")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
            }
        }
        .padding(.bottom, 8)
    }
    
    private var accountSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 6) {
                Image(systemName: "person.circle.fill")
                    .foregroundStyle(AppTheme.primary)
                Text("Account")
                    .font(.headline)
                    .foregroundStyle(AppTheme.textPrimary)
            }
            
            if signInService.isSignedIn {
                VStack(alignment: .leading, spacing: 12) {
                    if let name = signInService.userName {
                        HStack {
                            Text("Signed in as:")
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.textSecondary)
                            Text(name)
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundStyle(AppTheme.textPrimary)
                        }
                    }
                    
                    if let email = signInService.userEmail {
                        HStack {
                            Text("Email:")
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.textSecondary)
                            Text(email)
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.textPrimary)
                        }
                    }
                    
                    Button {
                        signInService.signOut()
                    } label: {
                        Text("Sign Out")
                            .font(.subheadline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(AppTheme.secondary)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
            } else {
                SignInWithAppleButton(.signIn) { request in
                    request.requestedScopes = [.fullName, .email]
                } onCompletion: { result in
                    switch result {
                    case .success(let authorization):
                        if let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential {
                            let userID = appleIDCredential.user
                            let email = appleIDCredential.email
                            let fullName = appleIDCredential.fullName
                            
                            // Save to Keychain
                            _ = KeychainService.saveUserIdentifier(userID)
                            if let email = email {
                                _ = KeychainService.saveUserEmail(email)
                            }
                            if let givenName = fullName?.givenName, let familyName = fullName?.familyName {
                                let name = "\(givenName) \(familyName)"
                                _ = KeychainService.saveUserName(name)
                            }
                            
                            // Update service state
                            signInService.userIdentifier = userID
                            signInService.isSignedIn = true
                            if let email = email {
                                signInService.userEmail = email
                            }
                            if let givenName = fullName?.givenName, let familyName = fullName?.familyName {
                                signInService.userName = "\(givenName) \(familyName)"
                            }
                        }
                    case .failure(let error):
                        print("Sign in with Apple failed: \(error.localizedDescription)")
                    }
                }
                .frame(height: 50)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding(18)
        .background(AppTheme.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.04), radius: 10, y: 5)
    }
    
    private var appearanceSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 6) {
                Image(systemName: "paintbrush.fill")
                    .foregroundStyle(AppTheme.accent)
                Text("Appearance")
                    .font(.headline)
                    .foregroundStyle(AppTheme.textPrimary)
            }
            
            Picker("Appearance", selection: $selectedAppearance) {
                ForEach(AppearanceMode.allCases, id: \.self) { mode in
                    HStack {
                        Image(systemName: mode == .light ? "sun.max.fill" : mode == .dark ? "moon.fill" : "circle.lefthalf.filled")
                        Text(mode.rawValue)
                    }
                    .tag(mode)
                }
            }
            .pickerStyle(.segmented)
        }
        .padding(18)
        .background(AppTheme.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.04), radius: 10, y: 5)
    }

    private var subscriptionSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 6) {
                Image(systemName: "crown.fill")
                    .foregroundStyle(Color(hex: "FFD700"))
                Text("Subscription")
                    .font(.headline)
                    .foregroundStyle(AppTheme.textPrimary)
            }

            if subscriptionService.isSubscribed {
                // Premium user view
                HStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Color(hex: "FFD700"), Color(hex: "FFA500")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 50, height: 50)

                        Image(systemName: "crown.fill")
                            .font(.title3)
                            .foregroundStyle(.white)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Premium Member")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundStyle(AppTheme.textPrimary)

                        Text("Unlimited recipe generations")
                            .font(.caption)
                            .foregroundStyle(AppTheme.textSecondary)
                    }

                    Spacer()

                    Image(systemName: "checkmark.circle.fill")
                        .font(.title2)
                        .foregroundStyle(AppTheme.primaryLight)
                }
                .padding(16)
                .background(
                    LinearGradient(
                        colors: [Color(hex: "FFD700").opacity(0.1), Color(hex: "FFA500").opacity(0.05)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 16))

                Button {
                    if let url = URL(string: "https://apps.apple.com/account/subscriptions") {
                        UIApplication.shared.open(url)
                    }
                } label: {
                    Text("Manage Subscription")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.primary)
                }
            } else {
                // Free user view
                VStack(spacing: 14) {
                    HStack(spacing: 14) {
                        ZStack {
                            Circle()
                                .fill(AppTheme.backgroundPrimary)
                                .frame(width: 50, height: 50)

                            Image(systemName: "sparkles")
                                .font(.title3)
                                .foregroundStyle(AppTheme.textMuted)
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Free Plan")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundStyle(AppTheme.textPrimary)

                            Text("\(usageTracker?.remainingFreeGenerations ?? 10) of 10 generations remaining")
                                .font(.caption)
                                .foregroundStyle(AppTheme.textSecondary)
                        }

                        Spacer()
                    }

                    // Usage progress bar
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(AppTheme.backgroundPrimary)
                                .frame(height: 8)

                            RoundedRectangle(cornerRadius: 4)
                                .fill(AppTheme.primaryGradient)
                                .frame(width: geometry.size.width * CGFloat(usageTracker?.generationsThisMonth ?? 0) / 10.0, height: 8)
                        }
                    }
                    .frame(height: 8)

                    Button {
                        showPaywall = true
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "crown.fill")
                            Text("Upgrade to Premium - $5.99/month")
                                .fontWeight(.semibold)
                        }
                        .font(.subheadline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            LinearGradient(
                                colors: [Color(hex: "FFD700"), Color(hex: "FFA500")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
            }
        }
        .padding(18)
        .background(AppTheme.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.04), radius: 10, y: 5)
    }

    private var dietSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 6) {
                Image(systemName: "leaf.fill")
                    .foregroundStyle(AppTheme.primaryLight)
                Text("Diet Type")
                    .font(.headline)
                    .foregroundStyle(AppTheme.textPrimary)
            }

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(DietType.allCases, id: \.self) { diet in
                    DietButton(
                        title: diet.rawValue,
                        isSelected: selectedDiet == diet,
                        color: AppTheme.primary
                    ) {
                        selectedDiet = diet
                    }
                }
            }
        }
        .padding(18)
        .background(AppTheme.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.04), radius: 10, y: 5)
    }

    private var allergiesSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 6) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(AppTheme.secondary)
                Text("Allergies & Restrictions")
                    .font(.headline)
                    .foregroundStyle(AppTheme.textPrimary)
            }

            FlowLayout(spacing: 10) {
                ForEach(Allergy.allCases, id: \.self) { allergy in
                    AllergyChip(
                        title: allergy.rawValue,
                        isSelected: selectedAllergies.contains(allergy)
                    ) {
                        if selectedAllergies.contains(allergy) {
                            selectedAllergies.remove(allergy)
                        } else {
                            selectedAllergies.insert(allergy)
                        }
                    }
                }
            }
        }
        .padding(18)
        .background(AppTheme.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.04), radius: 10, y: 5)
    }

    private var cuisineSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 6) {
                Image(systemName: "globe.americas.fill")
                    .foregroundStyle(AppTheme.accent)
                Text("Cuisine Preference")
                    .font(.headline)
                    .foregroundStyle(AppTheme.textPrimary)
            }

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(CuisineType.allCases, id: \.self) { cuisine in
                    DietButton(
                        title: cuisine.rawValue,
                        isSelected: selectedCuisine == cuisine,
                        color: AppTheme.accent
                    ) {
                        selectedCuisine = cuisine
                    }
                }
            }
        }
        .padding(18)
        .background(AppTheme.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.04), radius: 10, y: 5)
    }

    private var calorieSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 6) {
                Image(systemName: "flame.fill")
                    .foregroundStyle(AppTheme.secondary)
                Text("Calorie Target")
                    .font(.headline)
                    .foregroundStyle(AppTheme.textPrimary)
            }

            Text("Per serving (leave empty for no limit)")
                .font(.caption)
                .foregroundStyle(AppTheme.textMuted)

            HStack(spacing: 12) {
                HStack {
                    Text("Min")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.textMuted)
                    TextField("0", text: $calorieMin)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(AppTheme.textPrimary)
                }
                .padding(14)
                .background(AppTheme.backgroundPrimary)
                .clipShape(RoundedRectangle(cornerRadius: 12))

                Image(systemName: "arrow.right")
                    .foregroundStyle(AppTheme.textMuted)

                HStack {
                    Text("Max")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.textMuted)
                    TextField("∞", text: $calorieMax)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(AppTheme.textPrimary)
                }
                .padding(14)
                .background(AppTheme.backgroundPrimary)
                .clipShape(RoundedRectangle(cornerRadius: 12))

                Text("kcal")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
            }
        }
        .padding(18)
        .background(AppTheme.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.04), radius: 10, y: 5)
    }

    private func loadPreferences() {
        guard !hasLoaded else { return }
        hasLoaded = true

        if let prefs = preferences.first {
            selectedDiet = prefs.getDietType()
            selectedAllergies = Set(prefs.getAllergies())
            selectedCuisine = prefs.getCuisinePreference()
            selectedAppearance = prefs.getAppearanceMode()
            if let min = prefs.calorieMin {
                calorieMin = String(min)
            }
            if let max = prefs.calorieMax {
                calorieMax = String(max)
            }
            // Apply appearance on load
            appearanceManager.setAppearance(prefs.getAppearanceMode())
        }
    }

    private func savePreferences() {
        guard hasLoaded else { return }

        let prefs = userPreferences
        prefs.updateDietType(selectedDiet)
        prefs.updateAllergies(Array(selectedAllergies))
        prefs.updateCuisinePreference(selectedCuisine)
        prefs.calorieMin = Int(calorieMin)
        prefs.calorieMax = Int(calorieMax)
        prefs.updateAppearanceMode(selectedAppearance)
    }
}

struct DietButton: View {
    let title: String
    let isSelected: Bool
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundStyle(isSelected ? .white : AppTheme.textPrimary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(isSelected ? AnyShapeStyle(color) : AnyShapeStyle(AppTheme.backgroundPrimary))
                )
                .shadow(color: isSelected ? color.opacity(0.3) : .clear, radius: 6, y: 3)
        }
    }
}

struct AllergyChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.caption.weight(.bold))
                }
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            .foregroundStyle(isSelected ? .white : AppTheme.textPrimary)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(
                Capsule()
                    .fill(isSelected ? AnyShapeStyle(AppTheme.secondary) : AnyShapeStyle(AppTheme.backgroundPrimary))
            )
            .shadow(color: isSelected ? AppTheme.secondary.opacity(0.3) : .clear, radius: 4, y: 2)
        }
    }
}

#Preview {
    PreferencesView()
        .modelContainer(for: UserPreferences.self, inMemory: true)
}
