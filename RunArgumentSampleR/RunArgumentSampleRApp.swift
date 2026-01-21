//
//  RunArgumentSampleRApp.swift
//  RunArgumentSampleR
//
//  Created by Mohamed Salah on 21/01/2026.
//

import SwiftUI
import CoreData

@main
struct RunArgumentSampleRApp: App {
    let persistenceController = PersistenceController.shared

    init() {
        // Initialize configuration on app launch
        // This will log all active launch arguments if debug logging is enabled
        _ = AppConfiguration.shared

        // Disable animations for UI testing
        if AppConfiguration.shared.disableAnimations {
            UIView.setAnimationsEnabled(false)
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
