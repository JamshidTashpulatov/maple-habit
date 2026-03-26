//
//  OfferProductView.swift
//  Maple Habit
//
//  Created by Nodirbek Khudoyberdiev on 26/03/26.
//

import SwiftUI

struct OfferProductView: View {
    
    let price: String
    let period: String
    let periodSubtitle: String
    let isLoading: Bool
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 0) {
                Text(period)
                    .build(color: .white, font: .bold(23))
                
                Text(periodSubtitle)
                    .build(color: .white.opacity(0.65), font: .bold(15))
            }
            
            Spacer()
            
            Text(price)
                .build(color: .white, font: .bold(23))
        }
        .overlay(alignment: .center, content: {
            if isLoading {
                ProgressView()
                    .scaleEffect(1.5)
            }
        })
        .frame(maxWidth: .infinity)
        .padding(30)
        .frame(height: 120)
        .background(backgroundView)
    }
    
    private var backgroundView: some View {
        Image(.offerButtonBG)
            .resizable()
            .scaledToFill()
    }
}

#Preview {
    OfferProductView(
        price: "$54.99",
        period: "Annual",
        periodSubtitle: "A full year on maple",
        isLoading: false
    )
}
