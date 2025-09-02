//
//  APPFinalProject_CSE335App.swift
//  APPFinalProject_CSE335
//
//  Created by Kailey Arnold on 3/19/25.
//

import SwiftUI
import SwiftData

@main
struct APPFinalProject_CSE335App: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Task.self, Resource.self, LocationWrapper.self])
    }
}
