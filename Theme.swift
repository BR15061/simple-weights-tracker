//
//  Theme.swift
//  simple-weights-tracker
//
//  Shared design tokens: brand gradient and icon badge used across screens.
//

import SwiftUI

enum Theme {
    /// The brand "flame" gradient used for icon badges and highlights.
    static let flameGradient = LinearGradient(
        colors: [Color(red: 1.0, green: 0.55, blue: 0.25), Color(red: 0.91, green: 0.27, blue: 0.13)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

/// A rounded gradient square with a white SF Symbol, used as a row icon.
struct IconBadge: View {
    let systemImage: String

    var body: some View {
        Image(systemName: systemImage)
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: 40, height: 40)
            .background(Theme.flameGradient, in: .rect(cornerRadius: 10))
    }
}
