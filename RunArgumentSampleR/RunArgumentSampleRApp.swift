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

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
