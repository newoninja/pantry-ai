import SwiftUI
import StoreKit

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var subscriptionService = SubscriptionService.shared
    @State private var isPurchasing = false
    @State private var showError = false
    @State private var errorMessage = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 32) {
                    headerSection
                    benefitsSection
                    pricingSection
                    termsSection
                }
                .padding()
            }
            .background(AppTheme.backgroundPrimary)
            .navigationTitle("Go Premium")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundStyle(AppTheme.textMuted)
                    }
                }
            }
            .alert("Error", isPresented: $showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(errorMessage)
            }
        }
    }

    private var headerSection: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "FFD700"), Color(hex: "FFA500")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 100, height: 100)
                    .shadow(color: Color(hex: "FFD700").opacity(0.4), radius: 20, y: 10)

                Image(systemName: "crown.fill")
                    .font(.system(size: 44, weight: .medium))
                    .foregroundStyle(.white)
            }

            VStack(spacing: 8) {
                Text("Unlock Unlimited Recipes")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundStyle(AppTheme.textPrimary)
                    .multilineTextAlignment(.center)

                Text("You've used all 10 free recipes this month")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
            }
        }
        .padding(.top, 8)
    }

    private var benefitsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Premium Benefits")
                .font(.headline)
                .foregroundStyle(AppTheme.textPrimary)

            VStack(spacing: 14) {
                BenefitRow(
                    icon: "infinity",
                    title: "Unlimited Recipe Generation",
                    subtitle: "Create as many recipes as you want"
                )
                BenefitRow(
                    icon: "sparkles",
                    title: "Priority AI Processing",
                    subtitle: "Faster recipe suggestions"
                )
                BenefitRow(
                    icon: "heart.fill",
                    title: "Unlimited Favorites",
                    subtitle: "Save all your favorite recipes"
                )
                BenefitRow(
                    icon: "star.fill",
                    title: "Early Access",
                    subtitle: "Be first to try new features"
                )
            }
        }
        .padding(20)
        .background(AppTheme.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.04), radius: 12, y: 6)
    }

    private var pricingSection: some View {
        VStack(spacing: 16) {
            if let product = subscriptionService.monthlyProduct {
                VStack(spacing: 8) {
                    Text(product.displayPrice)
                        .font(.system(size: 44, weight: .bold))
                        .foregroundStyle(AppTheme.primary)

                    Text("per month")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.textSecondary)
                }

                Button {
                    Task {
                        await purchase()
                    }
                } label: {
                    HStack(spacing: 10) {
                        if isPurchasing {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Image(systemName: "crown.fill")
                            Text("Subscribe Now")
                                .fontWeight(.semibold)
                        }
                    }
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(
                        LinearGradient(
                            colors: [Color(hex: "FFD700"), Color(hex: "FFA500")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .shadow(color: Color(hex: "FFD700").opacity(0.4), radius: 12, y: 6)
                }
                .disabled(isPurchasing)
            } else {
                ProgressView()
                    .padding()
                Text("Loading subscription...")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textMuted)
            }

            Button {
                Task {
                    await subscriptionService.restorePurchases()
                    if subscriptionService.isSubscribed {
                        dismiss()
                    }
                }
            } label: {
                Text("Restore Purchases")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.primary)
            }
        }
    }

    private var termsSection: some View {
        VStack(spacing: 8) {
            Text("Cancel anytime. Subscription auto-renews monthly.")
                .font(.caption)
                .foregroundStyle(AppTheme.textMuted)
                .multilineTextAlignment(.center)

            HStack(spacing: 16) {
                Link("Terms of Use", destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!)
                Link("Privacy Policy", destination: URL(string: "https://www.apple.com/privacy/")!)
            }
            .font(.caption)
            .foregroundStyle(AppTheme.textSecondary)
        }
    }

    private func purchase() async {
        isPurchasing = true
        do {
            let success = try await subscriptionService.purchase()
            if success {
                dismiss()
            }
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
        isPurchasing = false
    }
}

// MARK: - Benefit Row

struct BenefitRow: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(AppTheme.primaryGradient)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(AppTheme.textPrimary)

                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(AppTheme.textSecondary)
            }

            Spacer()
        }
    }
}

#Preview {
    PaywallView()
}
