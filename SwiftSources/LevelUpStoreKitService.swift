import Foundation
import StoreKit

enum LevelUpStoreKitService {
    static let annualProductId = "levelup.pro.annual"
    static let monthlyProductId = "levelup.pro.monthly"

    private static let proProductIds: Set<String> = [
        annualProductId,
        monthlyProductId
    ]

    static func products() async throws -> [Product] {
        try await Product.products(for: Array(proProductIds))
    }

    static func purchasedProEntitlement() async -> Bool {
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result else { continue }
            if proProductIds.contains(transaction.productID) {
                return true
            }
        }

        return false
    }

    static func restorePurchases() async throws -> Bool {
        try await AppStore.sync()
        return await purchasedProEntitlement()
    }

    static func observeProTransactions(_ update: @escaping @MainActor (Bool) -> Void) -> Task<Void, Never> {
        Task.detached {
            for await result in Transaction.updates {
                guard case .verified(let transaction) = result else { continue }
                guard proProductIds.contains(transaction.productID) else {
                    await transaction.finish()
                    continue
                }

                let hasPro = await purchasedProEntitlement()
                await update(hasPro)
                await transaction.finish()
            }
        }
    }
}
