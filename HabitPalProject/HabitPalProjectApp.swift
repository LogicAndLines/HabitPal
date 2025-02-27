//
//  HabitPalProjectApp.swift
//  HabitPalProject
//
//  Created by Zeynep Turnalı on 12.01.2025.
//

import SwiftUI

@main
struct HabitPalProjectApp: App {
    let persistenceController = PersistenceController.shared
    
    init() {
        NotificationManager.shared.requestPermission()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView(context: persistenceController.container.viewContext)
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
