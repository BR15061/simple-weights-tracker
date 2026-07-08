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
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: Routine.self)
    }
}
