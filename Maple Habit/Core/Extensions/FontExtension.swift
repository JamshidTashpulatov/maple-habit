//
//  FontExtension.swift
//  Maple Habit
//
//  Created by Marsel Khasanov on 28/02/26.
//

import SwiftUI

// MARK: - Font weights
extension Font {
    static func regular(_ size: Int) -> Font   { .system(size: CGFloat(size), weight: .regular) }
    static func medium(_ size: Int) -> Font    { .system(size: CGFloat(size), weight: .medium) }
    static func semibold(_ size: Int) -> Font  { .system(size: CGFloat(size), weight: .semibold) }
    static func bold(_ size: Int) -> Font      { .system(size: CGFloat(size), weight: .bold) }
    static func heavy(_ size: Int) -> Font     { .system(size: CGFloat(size), weight: .heavy) }
}

// MARK: - Text builder
extension Text {
    func build(color: Color, font: Font, lineLimit: Int? = nil) -> some View {
        self
            .font(font)
            .foregroundColor(color)
            .lineLimit(lineLimit)
    }
}

