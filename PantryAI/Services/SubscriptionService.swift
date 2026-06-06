import Foundation
import StoreKit

@Observable
class SubscriptionService {
    static let shared = SubscriptionService()

    // Product ID - must match what you configure in App Store Connect
    static let monthlySubscriptionID = "com.owenspain.pantryai.premium.monthly"

    private(set) var products: [Product] = []
    private(set) var purchasedSubscriptions: [Product] = []
    private(set) var subscriptionStatus: Product.SubscriptionInfo.Status?

    var isSubscribed: Bool {
        subscriptionStatus?.state == .subscribed || subscriptionStatus?.state == .inGracePeriod
    }

    var monthlyProduct: Product? {
        products.first { $0.id == Self.monthlySubscriptionID }
    }

    private var updateListenerTask: Task<Void, Error>?

    init() {
        updateListenerTask = listenForTransactions()
        Task {
            await loadProducts()
            await updateSubscriptionStatus()
        }
    }

    deinit {
        updateListenerTask?.cancel()
    }

    // MARK: - Load Products

    func loadProducts() async {
        do {
            let storeProducts = try await Product.products(for: [Self.monthlySubscriptionID])
            await MainActor.run {
                self.products = storeProducts
            }
        } catch {
            print("Failed to load products: \(error)")
        }
    }

    // MARK: - Purchase

    func purchase() async throws -> Bool {
        guard let product = monthlyProduct else {
            throw SubscriptionError.productNotFound
        }

        let result = try await product.purchase()

        switch result {
        case .success(let verification):
            let transaction = try checkVerified(verification)
            await transaction.finish()
            await updateSubscriptionStatus()
            return true

        case .userCancelled:
            return false

        case .pending:
            return false

        @unknown default:
            return false
        }
    }

    // MARK: - Restore Purchases

    func restorePurchases() async {
        do {
            try await AppStore.sync()
            await updateSubscriptionStatus()
        } catch {
            print("Failed to restore purchases: \(error)")
        }
    }

    // MARK: - Update Status

    func updateSubscriptionStatus() async {
        var foundSubscription: Product.SubscriptionInfo.Status?
        let productID = Self.monthlySubscriptionID
        let product = monthlyProduct

        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result else { continue }

            if transaction.productID == productID {
                if let subscription = product?.subscription {
                    let statuses = try? await subscription.status
                    foundSubscription = statuses?.first { $0.state == .subscribed || $0.state == .inGracePeriod }
                }
            }
        }

        let finalStatus = foundSubscription
        await MainActor.run {
            self.subscriptionStatus = finalStatus
        }
    }

    // MARK: - Transaction Listener

    private func listenForTransactions() -> Task<Void, Error> {
        Task.detached {
            for await result in Transaction.updates {
                do {
                    let transaction = try self.checkVerified(result)
                    await self.updateSubscriptionStatus()
                    await transaction.finish()
                } catch {
                    print("Transaction failed verification: \(error)")
                }
            }
        }
    }

    // MARK: - Verification

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw SubscriptionError.verificationFailed
        case .verified(let safe):
            return safe
        }
    }
}

// MARK: - Errors

enum SubscriptionError: LocalizedError {
    case productNotFound
    case verificationFailed
    case purchaseFailed

    var errorDescription: String? {
        switch self {
        case .productNotFound:
            return "Subscription product not found"
        case .verificationFailed:
            return "Transaction verification failed"
        case .purchaseFailed:
            return "Purchase failed"
        }
    }
}
