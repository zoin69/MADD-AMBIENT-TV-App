//
//  AMBIENTApp.swift
//  AMBIENT
//
//  Created by IM Student on 2025-11-23.
//

import SwiftUI
import CoreData

@main
struct AMBIENTApp: App {
    let persistenceController = PersistenceController.shared
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            Group {
                if appState.currentUserID == nil {
                    ProfileSelectionView()
                } else {
                    ContentView()
                }
            }
            .id(appState.currentUserID ?? UUID())
            .environment(\.managedObjectContext, persistenceController.container.viewContext)
            .environmentObject(appState)
        }
    }
}
