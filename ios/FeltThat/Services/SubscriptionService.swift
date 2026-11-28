import Foundation
import StoreKit
import FeltThatCore

@Observable
final class SubscriptionService {
    static let monthlyID = "feltthat.pro.monthly"
    static let yearlyID = "feltthat.pro.yearly"
    static let productIDs: Set<String> = [monthlyID, yearlyID]

    var products: [Product] = []
    var purchasedProductIDs: Set<String> = []
    var isLoading = false
    var errorMessage: String?

    var isPro: Bool {
        !purchasedProductIDs.isEmpty
    }

    var maxZones: Int { isPro ? 5 : 1 }

    var effectiveMinimumMagnitude: Double {
        isPro ? UserPreferences.proMinimumMagnitude : UserPreferences.freeMinimumMagnitude
    }

    func loadProducts() async {
        isLoading = true
        defer { isLoading = false }
        do {
            products = try await Product.products(for: SubscriptionService.productIDs)
                .sorted { $0.price < $1.price }
            await refreshEntitlements()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func purchase(_ product: Product) async throws {
        let result = try await product.purchase()
        switch result {
        case .success(let verification):
            let transaction = try checkVerified(verification)
            await transaction.finish()
            await refreshEntitlements()
        case .userCancelled, .pending:
            break
        @unknown default:
            break
        }
    }

    func restore() async {
        do {
            try await StoreKit.AppStore.sync()
            await refreshEntitlements()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func refreshEntitlements() async {
        var active: Set<String> = []
        for await result in Transaction.currentEntitlements {
            if let transaction = try? checkVerified(result),
               SubscriptionService.productIDs.contains(transaction.productID) {
                active.insert(transaction.productID)
            }
        }
        purchasedProductIDs = active
    }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw StoreError.failedVerification
        case .verified(let safe):
            return safe
        }
    }

    enum StoreError: Error {
        case failedVerification
    }
}