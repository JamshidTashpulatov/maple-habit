//
//  HighlightLabel.swift
//  Maple Habit
//
//  Created by Nodirbek Khudoyberdiev on 23/03/26.
//

import SwiftUI

struct HighlightLabel: View {
    let title: String
    var body: some View {
        HStack(spacing: 9) {
            Text(title)
                .build(color: .blackButtonBGColor, font: .bold(20), lineLimit: 1)
            Image(systemName: "checkmark")
                .font(.semibold(13))
                .foregroundStyle(.black.opacity(0.3))
        }
    }
}
