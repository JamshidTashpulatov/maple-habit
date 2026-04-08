//
//  ViewExtension.swift
//  Maple Habit
//
//  Created by Nodirbek Khudoyberdiev on 25/03/26.
//

import SwiftUI
import StoreKit

extension View {
    func mailTo(_ mail: String){
        if let url = URL(string: "mailto:\(mail)") {
          if #available(iOS 10.0, *) {
            UIApplication.shared.open(url)
          } else {
            UIApplication.shared.openURL(url)
          }
        }
    }
    
    func rateApp(){
        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene  {
            DispatchQueue.main.async {
                if #available(iOS 16.0, *) {
                    AppStore.requestReview(in: scene)
                } else {
                    SKStoreReviewController.requestReview(in: scene)
                }
            }
        }
    }
    
    func openUrl(_ urlString: String){
        if let url = URL(string: urlString) {
            UIApplication.shared.open(url)
        }
    }

    /// iOS-like progressive blur masked to one edge.
    /// Use as a background/overlay layer to soften hard clipping.
    @ViewBuilder
    func maskedVariableBlur(
        edge: Edge = .top,
        height: CGFloat = 64,
        baseColor: Color = .clear,
        materialOpacity: Double = 0.95
    ) -> some View {
        ZStack {
            baseColor
            Rectangle()
                .fill(.ultraThinMaterial)
                .opacity(materialOpacity)
                .mask(
                    LinearGradient(
                        stops: [
                            .init(color: .black, location: 0.0),
                            .init(color: .black.opacity(0.85), location: 0.35),
                            .init(color: .black.opacity(0.25), location: 0.75),
                            .init(color: .clear, location: 1.0)
                        ],
                        startPoint: edge == .top ? .top : .bottom,
                        endPoint: edge == .top ? .bottom : .top
                    )
                )
        }
        .frame(height: height)
    }
}
