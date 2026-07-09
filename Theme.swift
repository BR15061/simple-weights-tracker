//
//  Theme.swift
//  simple-weights-tracker
//
//  Shared design tokens and user-configurable appearance settings.
//

import SwiftUI
import UIKit

/// Keys for settings persisted with @AppStorage.
enum SettingsKeys {
    static let appearance = "appearance"
    static let themeColor = "themeColor"
    static let weightUnit = "weightUnit"
}

/// Light/dark mode preference.
enum AppearanceMode: String, CaseIterable, Identifiable {
    case system, light, dark

    var id: Self { self }

    var label: String {
        switch self {
        case .system: "System"
        case .light: "Light"
        case .dark: "Dark"
        }
    }

    /// The interface style to force, or .unspecified to follow the system.
    var uiStyle: UIUserInterfaceStyle {
        switch self {
        case .system: .unspecified
        case .light: .light
        case .dark: .dark
        }
    }
}

/// Applies the selected appearance to every window of the app.
/// Uses UIKit's window override because preferredColorScheme only affects
/// a single presentation, so changes made from the Settings sheet would
/// not restyle the rest of the app.
struct AppearanceOverride: ViewModifier {
    @AppStorage(SettingsKeys.appearance) private var appearance: AppearanceMode = .system

    func body(content: Content) -> some View {
        content
            .onAppear(perform: apply)
            .onChange(of: appearance) { apply() }
    }

    private func apply() {
        for case let windowScene as UIWindowScene in UIApplication.shared.connectedScenes {
            for window in windowScene.windows {
                window.overrideUserInterfaceStyle = appearance.uiStyle
            }
        }
    }
}

extension View {
    /// Keeps the app's windows in sync with the appearance setting.
    func appearanceOverride() -> some View {
        modifier(AppearanceOverride())
    }
}

/// User-selectable accent theme used for tint and icon badges.
enum ThemeColor: String, CaseIterable, Identifiable {
    case flame, ocean, forest, violet

    var id: Self { self }

    var label: String {
        switch self {
        case .flame: "Flame"
        case .ocean: "Ocean"
        case .forest: "Forest"
        case .violet: "Violet"
        }
    }

    /// The main tint color applied app-wide.
    var color: Color {
        switch self {
        case .flame: Color(red: 0.96, green: 0.37, blue: 0.17)
        case .ocean: Color(red: 0.10, green: 0.51, blue: 0.93)
        case .forest: Color(red: 0.13, green: 0.65, blue: 0.40)
        case .violet: Color(red: 0.55, green: 0.35, blue: 0.96)
        }
    }

    /// The badge gradient derived from the theme.
    var gradient: LinearGradient {
        let colors: [Color] = switch self {
        case .flame: [Color(red: 1.0, green: 0.55, blue: 0.25), Color(red: 0.91, green: 0.27, blue: 0.13)]
        case .ocean: [Color(red: 0.25, green: 0.65, blue: 1.0), Color(red: 0.05, green: 0.36, blue: 0.85)]
        case .forest: [Color(red: 0.30, green: 0.78, blue: 0.47), Color(red: 0.07, green: 0.50, blue: 0.32)]
        case .violet: [Color(red: 0.68, green: 0.48, blue: 1.0), Color(red: 0.42, green: 0.22, blue: 0.85)]
        }
        return LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

/// The unit label shown next to weights. No conversion is applied;
/// weights are stored as entered.
enum WeightUnit: String, CaseIterable, Identifiable {
    case kilograms, pounds

    var id: Self { self }

    var symbol: String {
        switch self {
        case .kilograms: "kg"
        case .pounds: "lbs"
        }
    }
}

/// A rounded gradient square with a white SF Symbol, used as a row icon.
/// Follows the user's selected theme color.
struct IconBadge: View {
    let systemImage: String
    @AppStorage(SettingsKeys.themeColor) private var themeColor: ThemeColor = .flame

    var body: some View {
        Image(systemName: systemImage)
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: 40, height: 40)
            .background(themeColor.gradient, in: .rect(cornerRadius: 10))
    }
}
