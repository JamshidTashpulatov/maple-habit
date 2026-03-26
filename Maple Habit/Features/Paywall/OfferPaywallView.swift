//
//  OfferPaywallView.swift
//  Maple Habit
//
//  Created by Nodirbek Khudoyberdiev on 25/03/26.
//

import SwiftUI

struct OfferPaywallView: View {
    
    @StateObject var viewModel = PaywallViewModel(isOfferPaywall: true)
    @Environment(\.dismiss) var dismiss
    @State private var remainingSeconds: Int = 120
    @State private var timer: Timer?
    
    var formattedTime: String {
        let hours = remainingSeconds / 3600
        let minutes = (remainingSeconds % 3600) / 60
        let seconds = remainingSeconds % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }
    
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
        .onAppear {
            startTimer()
        }
        .onDisappear {
            timer?.invalidate()
        }
    }
    
    var contentView: some View {
        VStack(spacing: 30) {
            titleView
            DashedLine()
                .padding(.horizontal, -30)
            
            Spacer()
            
            Text("-80%")
                .build(color: .primaryButtonTitleColor.opacity(0.79), font: .system(size: 97, weight: .black), lineLimit: 1)
                .minimumScaleFactor(0.5)
            
            ringView
            
            OfferProductView(
                price: viewModel.selectedProduct()?.price ?? "",
                period: viewModel.selectedProduct()?.period ?? "",
                periodSubtitle: viewModel.selectedProduct()?.periodType.subtitle ?? "",
                isLoading: viewModel.loadingProduct
            )
            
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
            Text("Flash Sale!")
                .build(color: .blackButtonBGColor, font: .bold(24))
            Text("More insights. More streaks. More motivation. Get the habit tracker that helps you achieve your goals faster!")
                .build(color: .grayColor4, font: .medium(15))
        }
        .multilineTextAlignment(.center)
    }
    
    var ringView: some View {
        HStack(spacing: 12) {
            Image(.leftRing)
            VStack(spacing: 0) {
                Text("Expires in")
                    .build(color: Color(hex: "535353").opacity(0.2), font: .bold(14), lineLimit: 1)
                Text(formattedTime)
                    .build(color: .black, font: .bold(40), lineLimit: 1)
                    .minimumScaleFactor(0.5)
                    .monospacedDigit()
            }
            Image(.rightRing)
        }
    }
    
    func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if remainingSeconds > 0 {
                remainingSeconds -= 1
            } else {
                timer?.invalidate()
            }
        }
    }
    
}

#Preview {
    OfferPaywallView()
}
