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
}
