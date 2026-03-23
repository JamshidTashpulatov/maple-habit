//
//  ProductView.swift
//  Maple Habit
//
//  Created by Nodirbek Khudoyberdiev on 23/03/26.
//

import SwiftUI

struct ProductView: View {
    
    let price: String
    let subtitle: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(price)
                .build(color: .white, font: .bold(45))
            
            Text(subtitle)
                .build(color: .white.opacity(0.77), font: .medium(10))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .frame(height: 135, alignment: .bottom)
        .background(backgroundView)
    }
    
    private var backgroundView: some View {
        Image(.paywallButton)
            .resizable()
            .scaledToFill()
    }
}
