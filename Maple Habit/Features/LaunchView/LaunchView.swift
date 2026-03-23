//
//  LaunchView.swift
//  Maple Habit
//
//  Created by Nodirbek Khudoyberdiev on 23/03/26.
//

import SwiftUI

struct LaunchView: View {
    
    @StateObject var viewModel = LaunchViewModel()
    
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            
            ProgressView()
                .scaleEffect(2)
        }
        .onAppear(perform: viewModel.onAppear)
    }
}

#Preview {
    LaunchView()
}
