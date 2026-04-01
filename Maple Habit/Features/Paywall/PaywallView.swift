//
//  PaywallView.swift
//  Maple Habit
//
//  Created by Nodirbek Khudoyberdiev on 22/03/26.
//

import SwiftUI

struct PaywallView: View {
    
    @StateObject var viewModel = PaywallViewModel(isOfferPaywall: false)
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            contentView
                .padding(.horizontal, 30)
                .padding(.bottom, 8)
                .padding(.top, 40)
        }
        .overlay(alignment: .top) {
            topBarView
        }
        .onChange(of: viewModel.closed) { closed in
            if closed {
                dismiss()
            }
        }
    }
    
    var contentView: some View {
        VStack(spacing: 16) {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    Image(.iconSmall)
                    Image(.appRating)
                }
                DashedLine()
                VStack(spacing: 6) {
                    Text("Get access to unlimited habits")
                        .build(color: .black, font: .bold(28))
                        .multilineTextAlignment(.center)
                    HStack(spacing: 16) {
                        Image(.highlight1)
                        Image(.highlight2)
                    }
                }
            }
            
            productListView
            
            PaywallTrialView(isOn: $viewModel.isTrialOn)
                .padding(.bottom, 12)
            
            FullWidthButton(
                title: "Unlock Pro Now",
                style: .primary,
                image: .unlock,
                isLoading: viewModel.isLoading,
                action: viewModel.purchase
            )
            
            Text("Bill reoccurs • Cancel at anytime")
                .build(color: .grayColor4, font: .medium(14))
        }
    }
    
    var productListView: some View {
        ForEach(viewModel.products) { product in
            Button {
                viewModel.currentProduct = product
                viewModel.isTrialOn = product.hasTrial
            } label: {
                ProductView(
                    price: product.price,
                    period: product.period,
                    periodSubtitle: product.periodType.title,
                    isSelected: viewModel.currentProduct == product
                )
            }
        }
    }
    
    var topBarView: some View {
        HStack {
            Button(action: viewModel.restore) {
                Text("Restore")
                    .build(color: .blackButtonBGColor, font: .semibold(14))
            }
            Spacer()
            Button(action: viewModel.onDismiss) {
                Image(.xmarkWithBG)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 23)
    }
    
}

#Preview {
    PaywallView()
}
