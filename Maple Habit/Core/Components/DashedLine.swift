//
//  DashedLine.swift
//  Maple Habit
//
//  Created by Nodirbek Khudoyberdiev on 23/03/26.
//

import SwiftUI

struct DashedLine: View {
    var body: some View {
        Rectangle()
            .stroke(style: StrokeStyle(lineWidth: 1, dash: [2, 2]))
            .foregroundColor(.dashColor)
            .frame(height: 1)
    }
}
