//
//  OfferProductView.swift
//  Maple Habit
//
//  Created by Nodirbek Khudoyberdiev on 26/03/26.
//

import SwiftUI

struct ProductView: View {
    
    let price: String
    let period: String
    let periodSubtitle: String
    var isSelected: Bool = false
    
    var body: some View {
        HStack(spacing: 16) {
            Image(isSelected ? .selected : .notSelected)
            VStack(alignment: .leading, spacing: 0) {
                Text(period)
                    .build(color: isSelected ? .white : .black, font: .bold(23))
                
                Text(periodSubtitle)
                    .build(color: isSelected ? .white.opacity(0.65) : .black.opacity(0.3), font: .bold(15))
            }
            
            Spacer()
            
            Text(price)
                .build(color: isSelected ? .white : .black, font: .bold(23))
        }
        .frame(maxWidth: .infinity)
        .padding(22)
        .frame(height: 120)
        .background(backgroundView)
    }
    
    @ViewBuilder
    private var backgroundView: some View {
        if isSelected {
            Image(.offerButtonBG)
                .resizable()
                .scaledToFill()
        } else {
            RoundedRectangle(cornerRadius: 25)
                .fill(Color.productBackground)
        }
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
