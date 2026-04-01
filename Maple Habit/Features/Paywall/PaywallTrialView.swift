//
//  PaywallTrialView.swift
//  Maple Habit
//
//  Created by Nodirbek Khudoyberdiev on 01/04/26.
//

import SwiftUI

struct PaywallTrialView: View {
    @Binding var isOn: Bool
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Start free, decide later")
                    .build(color: .black, font: .bold(16), lineLimit: 1)
                Text("Free for 7 days, no commitment")
                    .build(color: .black.opacity(0.3), font: .bold(14), lineLimit: 1)
            }
            .multilineTextAlignment(.leading)
            Spacer()
            
            Toggle("", isOn: $isOn)
                .frame(width: 64)
        }
    }
}
