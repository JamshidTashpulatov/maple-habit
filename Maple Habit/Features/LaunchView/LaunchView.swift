//
//  LaunchView.swift
//  Maple Habit
//
//  Created by Nodirbek Khudoyberdiev on 23/03/26.
//

import SwiftUI

struct LaunchView: View {

    @StateObject var viewModel = LaunchViewModel()
    @State private var rotation: Double = 0

    var body: some View {
        ZStack {
            // Green gradient background
            LinearGradient(
                colors: [Color(hex: "A6D83D"), Color(hex: "87B624")],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            // Rotating starburst rays — dark green tint like the design
            StarburstShape(rays: 24)
                .fill(Color(hex: "4A9E10").opacity(0.55))
                .scaleEffect(3)
                .rotationEffect(.degrees(rotation))
                .ignoresSafeArea()
                .onAppear {
                    withAnimation(.linear(duration: 20).repeatForever(autoreverses: false)) {
                        rotation = 360
                    }
                }

            // App icon — centered
            Image("splashappicon")
                .resizable()
                .scaledToFit()
                .frame(width: 120, height: 120)
                .shadow(color: .black.opacity(0.15), radius: 20, y: 8)
        }
        .onAppear(perform: viewModel.onAppear)
    }
}

#Preview {
    LaunchView()
}
