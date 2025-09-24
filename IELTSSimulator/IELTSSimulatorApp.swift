//
//  IELTSSimulatorApp.swift
//  IELTSSimulator
//
//  Created by Mario Moschetta on 24/09/25.
//

import SwiftUI
import SwiftData
import FirebaseCore
import FirebaseAI

@main
struct IELTSSimulatorApp: App {
    init() {
        FirebaseApp.configure()
        // TODO: App Check setup can be added here when ready
    }
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            IELTSSession.self,
            IELTSPart.self,
            Transcript.self
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
