//
//  simple_weights_trackerApp.swift
//  simple-weights-tracker
//
//  Created by Ben  Ristow on 2026/07/08.
//

import SwiftUI
import SwiftData

@main
struct simple_weights_trackerApp: App {
    @AppStorage(SettingsKeys.themeColor) private var themeColor: ThemeColor = .flame

    var body: some Scene {
        WindowGroup {
            ContentView()
                .tint(themeColor.color)
                .appearanceOverride()
        }
        .modelContainer(for: Routine.self)
    }
}
