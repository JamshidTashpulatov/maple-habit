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
        VStack(spacing: 24) {
            titleView
            DashedLine()
                .padding(.horizontal, -30)
            scrollContentView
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
        .padding(.horizontal, 30)
        .padding(.top, 68)
        .padding(.bottom, 8)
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
    
    var titleView: some View {
        VStack(spacing: 8){
            Text("Grow stronger habits daily")
                .build(color: .blackButtonBGColor, font: .bold(24))
            Text("More power. More clarity. More growth.")
                .build(color: .grayColor4, font: .medium(15))
        }
        .multilineTextAlignment(.center)
    }
    
    @ViewBuilder
    var scrollContentView: some View {
        let selectedProduct = viewModel.selectedProduct()
        ScrollView(showsIndicators: false) {
            pickerView
            ProductView(price: selectedProduct?.price ?? "", subtitle: selectedProduct?.periodType.title ?? "")
                .padding(.top, 24)
            highlightView
                .padding(.top, 8)
        }
    }
    
    var pickerView: some View {
        Picker("", selection: $viewModel.selectedSegment) {
            ForEach(0..<viewModel.products.count, id: \.self) { index in
                Text(viewModel.products[index].period).tag(index)
            }
        }
        .pickerStyle(.segmented)
    }

    var highlightView: some View {
        VStack(spacing: 30) {
            ForEach(viewModel.highlights, id: \.self){ text in
                HighlightLabel(title: text)
            }
        }
    }
    
}

#Preview {
    PaywallView()
}
