//
//  GlassEffect.swift
//  Maple Habit
//
//  Created by needsomevibe on 16/04/26.
//
import SwiftUI

extension View {
    @ViewBuilder
    func glassEffectIfAvailable(
        tintColor: Color,
        in shape: some Shape
    ) -> some View {
        if #available(iOS 26.0, *) {
            // Build Glass here — only compiled on iOS 26+
            let style = Glass.regular.tint(tintColor).interactive()
            self.glassEffect(style, in: shape)
        } else {
            self
        }
    }
}
