//
//  PaywallViewModel.swift
//  Maple Habit
//
//  Created by Nodirbek Khudoyberdiev on 22/03/26.
//

import Foundation
import Combine

class PaywallViewModel: ObservableObject {
    
    @Published var selectedSegment = 0
    @Published var products: [SubscriptionManagerViewModel] = []
    @Published var closed = false
    @Published var isLoading = false
    @Published var offerProduct: SubscriptionManagerViewModel?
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
            .assign(to: \.products, on: self)
            .store(in: &cancellables)
        
        subsManager.$offerProduct
            .assign(to: \.offerProduct, on: self)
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
        return products[safe: selectedSegment]
    }
    
}
