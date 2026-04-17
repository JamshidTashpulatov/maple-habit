//
//  SubscriptionManagerViewModel.swift
//  Maple Habit
//
//  Created by Nodirbek Khudoyberdiev on 23/03/26.
//


import Combine
import UIKit
import StoreKit

struct SubscriptionManagerViewModel: Equatable, Identifiable {
    let id: String
    let price: String
    let period: String
    let product: Product
    let periodType: SubscriptionPeriodType
    let numericPrice: Decimal
    let hasTrial: Bool
    var discountPercent: String?
}

enum SubscriptionPeriodType {
    case month
    case year
    case week
    
    var title: String {
        switch self {
        case .month:
            return "Billed Monthly"
        case .year:
            return "Billed Anually"
        case .week:
            return "Billed Weekly"
        }
    }
    
    var subtitle: String {
        switch self {
        case .month:
            return "A full month on maple"
        case .year:
            return "A full year on maple"
        case .week:
            return "A full week on maple"
        }
    }
}

@MainActor
class SubscriptionManager: ObservableObject {
    static let shared = SubscriptionManager()
    
    @Published var products: [SubscriptionManagerViewModel] = []
    @Published var offerProduct: SubscriptionManagerViewModel?
    @Published var isSubscribed: Bool = false
    @Published var currentProduct: Product?
    @Published var subscriptionStatus: Product.SubscriptionInfo.Status?

    private var updatesTask: Task<Void, Never>? = nil
    
    struct Constants {
        static let allSubscriptionProductIds: [String] = AppConstants.inAppSubscriptions
    }

    private init(){
        Task {
            await fetchSubscriptionStatus()
            observeTransactionUpdates()
        }
    }

    deinit {
        updatesTask?.cancel()
    }

    // MARK: - Fetch Product

    func fetchProducts() async {
        do {
            let storeProducts = try await Product.products(for: Constants.allSubscriptionProductIds)
            let offerProducts = try await Product.products(for: [AppConstants.offerProductID])
            
            var mappedProducts: [SubscriptionManagerViewModel] = storeProducts.compactMap { product in
                guard let subscription = product.subscription else { return nil }

                let price = product.displayPrice
                let priceDecimal = product.price
                let unit = subscription.subscriptionPeriod.unit
                let value = subscription.subscriptionPeriod.value

                var periodType: SubscriptionPeriodType = .month
                let period: String

                switch (unit, value) {
                case (.week, 1):
                    period = "Weekly"
                    periodType = .week
                case (.month, 1):
                    period = "Monthly"
                    periodType = .month
                case (.year, 1):
                    period = "Yearly"
                    periodType = .year
                default:
                    period = "\(value)/\(unit)"
                }

                return SubscriptionManagerViewModel(
                    id: product.id,
                    price: price,
                    period: period,
                    product: product,
                    periodType: periodType,
                    numericPrice: priceDecimal,
                    hasTrial: subscription.introductoryOffer != nil,
                    discountPercent: nil
                )
            }

            mappedProducts = mappedProducts.map { product in
                SubscriptionManagerViewModel(
                    id: product.id,
                    price: product.price,
                    period: product.period,
                    product: product.product,
                    periodType: product.periodType,
                    numericPrice: product.numericPrice,
                    hasTrial: product.product.subscription?.introductoryOffer != nil,
                    discountPercent: product.periodType == .year ? "33%" : nil
                )
            }

            self.products = mappedProducts

            if let offer = offerProducts.first,
               let subscription = offer.subscription {

                let unit = subscription.subscriptionPeriod.unit
                let value = subscription.subscriptionPeriod.value

                let periodType: SubscriptionPeriodType
                let period: String

                switch (unit, value) {
                case (.week, 1):
                    period = "Weekly"
                    periodType = .week
                case (.month, 1):
                    period = "Monthly"
                    periodType = .month
                case (.year, 1):
                    period = "Yearly"
                    periodType = .year
                default:
                    period = "\(value)/\(unit)"
                    periodType = .month
                }

                self.offerProduct = SubscriptionManagerViewModel(
                    id: offer.id,
                    price: offer.displayPrice,
                    period: period,
                    product: offer,
                    periodType: periodType,
                    numericPrice: offer.price,
                    hasTrial: subscription.introductoryOffer != nil,
                    discountPercent: "80%"
                )
            }

        } catch {
            print("Failed to fetch products: \(error)")
        }
    }

    // MARK: - Purchase

    func purchase(_ product: Product) async -> Bool {
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                let transaction = try verification.payloadValue
                await transaction.finish()
                return await fetchSubscriptionStatus()
            case .userCancelled, .pending:
                return false
            @unknown default:
                break
            }
        } catch {
            print("Purchase error: \(error)")
            return false
        }
        return false
    }

    // MARK: - Subscription Status
    
    @discardableResult
    func fetchSubscriptionStatus() async -> Bool {
        do {
            for await status in Transaction.currentEntitlements {
                guard case .verified(let transaction) = status else { continue }

                if let product = try? await Product.products(for: [transaction.productID]).first,
                    let subscription = product.subscription {
                    let statuses = try await subscription.status
                    for status in statuses {
                        if case .subscribed = status.state {
                            self.isSubscribed = true
                            self.currentProduct = product
                            self.subscriptionStatus = status
                            UserDefaultsStore.isSubscribed = true
                            return true
                        }
                    }
                }
            }

            self.isSubscribed = false
            return false
        } catch {
            print("Error fetching subscription status: \(error)")
            self.isSubscribed = false
        }
        return false
    }

    // MARK: - Restore Purchases

    func restorePurchases() async {
        do {
            try await AppStore.sync()
            await fetchSubscriptionStatus()
        } catch {
            print("Restore failed: \(error)")
        }
    }

    // MARK: - Transaction Updates

    private func observeTransactionUpdates() {
        updatesTask = Task {
            for await update in Transaction.updates {
                guard case .verified(let transaction) = update else { continue }
                await transaction.finish()
                await fetchSubscriptionStatus()
            }
        }
    }
    
    func canUse(completion: Closure<Bool>?, showPaywall: VoidBlock?) {
         if !UserDefaultsStore.isSubscribed {
            if AppConstants.freeLimit == UserDefaultsStore.usedCount {
                completion?(false)
                showPaywall?()
                return
            }
            completion?(true)
            return
        } else {
            completion?(true)
        }
        
    }
}

extension Decimal {
    func asDouble() -> Double {
        return NSDecimalNumber(decimal: self).doubleValue
    }
}
