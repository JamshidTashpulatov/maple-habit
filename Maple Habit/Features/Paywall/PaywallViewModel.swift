//
//  PaywallViewModel.swift
//  Maple Habit
//
//  Created by Nodirbek Khudoyberdiev on 22/03/26.
//

import Foundation
import Combine

@MainActor
class PaywallViewModel: ObservableObject {
    
    @Published var currentProduct: SubscriptionManagerViewModel?
    @Published var products: [SubscriptionManagerViewModel] = []
    @Published var closed = false
    @Published var isLoading = false
    @Published var offerProduct: SubscriptionManagerViewModel?
    @Published var loadingProduct = false
    @Published var isTrialOn = false
    let subsManager: SubscriptionManager = .shared
    let isOfferPaywall: Bool
    let highlights: [String] = [
        "Track unlimited habits",
        "Get smart AI suggestions",
        "Set multiple reminders",
        "Sync & stay private"
    ]
    
    private var cancellables = Set<AnyCancellable>()
    
    init(isOfferPaywall: Bool){
        self.isOfferPaywall = isOfferPaywall
        subsManager.$products
            .handleEvents(receiveOutput: { products in
                self.currentProduct = products.first
                self.isTrialOn = self.currentProduct?.hasTrial ?? false
            })
            .assign(to: \.products, on: self)
            .store(in: &cancellables)
        loadingProduct = true
        subsManager.$offerProduct
            .handleEvents(receiveOutput: { _ in
                self.loadingProduct = false
            })
            .assign(to: \.offerProduct, on: self)
            .store(in: &cancellables)
        
        $isTrialOn
            .sink(receiveValue: { isTrialOn in
                self.currentProduct = self.products.first(where: { $0.hasTrial == isTrialOn })
            })
            .store(in: &cancellables)
    }
    
    func restore(){
        isLoading = true
        Task {
            await subsManager.restorePurchases()
            isLoading = false
            if subsManager.isSubscribed {
                closed = true
            }
        }
    }
    
    func onDismiss(){
        closed = true
    }
    
    func purchase(){
        guard let currentPackage = selectedProduct() else { return }
        isLoading = true
        Task {
            let isPremium = await subsManager.purchase(currentPackage.product)
            isLoading = false
            if isPremium {
                closed = true
            }
        }
    }
    
    func selectedProduct() -> SubscriptionManagerViewModel? {
        if isOfferPaywall {
            return offerProduct
        }
        return currentProduct
    }
    
}
