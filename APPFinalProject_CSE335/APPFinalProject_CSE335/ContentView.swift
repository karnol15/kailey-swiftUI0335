//
//  ContentView.swift
//  APPFinalProject_CSE335
//
//  Created by Kailey Arnold on 3/19/25.
//


import SwiftUI
import SwiftData


struct ContentView: View {
    @Environment(\.modelContext) private var modelContext

    @StateObject private var taskVM = TaskViewModel()
    @StateObject private var resourceVM = ResourceViewModel()
    @StateObject private var mapVM = mapViewModel()
    @StateObject private var dictVM = WordViewModel()

    
    var body: some View {
        TabView {
            TaskListView()
                .environmentObject(taskVM)
                .tabItem {
                    Label("Tasks", systemImage: "checklist")
                }
            
            MapView()
                .environmentObject(mapVM)
                .environmentObject(taskVM)
                .tabItem {
                    Label("Map", systemImage: "map")
                }
            
            ResourceListView()
                .environmentObject(resourceVM)
                .tabItem {
                    Label("Resources", systemImage: "globe")
                }
            dictionaryView(viewModel: dictVM)
                .tabItem{
                    Label("Dictionary", systemImage: "book")
                }
        }
        .onAppear {
            taskVM.setModelContext(modelContext)
            resourceVM.setModelContext(modelContext)
        }
    }
}


#Preview {
    ContentView()
}
