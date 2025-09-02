//
//  taskViewModel.swift
//  APPFinalProject_CSE335
//
//  Created by hjagdeep on 4/15/25.
//

import SwiftData
import MapKit
import Foundation
import SwiftUI

class TaskViewModel: ObservableObject {
    
    @Published var tasks: [Task] = []
    @Published var selectedTask: Task?
    @Published var showingAddSheet: Bool = false
    @Published var searchText: String = ""
    @Published var selectedLocationType = "Study"
    @Published var mapRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 33.424564, longitude: -111.928001),
        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
    )
    
    var modelContext: ModelContext?
    
    // NEW: allow modelContext to be set later
    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
        fetchTasks()
    }
    
    func fetchTasks() {
        guard let context = modelContext else { return }
        let descriptor = FetchDescriptor<Task>(
            sortBy: [SortDescriptor(\Task.dueDate)]
        )
        tasks = (try? context.fetch(descriptor)) ?? []
    }
    
    init() {
        // modelContext will be injected later
    }
    
    func addTask(name: String, subject: String, about: String?, dueDate: Date) {
        guard let context = modelContext else { return }
        print("in add: \(name)")
        let newTask = Task(name: name, subject: subject, about: about, dueDate: dueDate)
        tasks.append(newTask)
        context.insert(newTask)
        try? context.save()
        fetchTasks()
    }
    
    func toggleComplete(task: Task) {
        guard let context = modelContext else { return }
        task.isCompleted.toggle()
        try? context.save()
    }
    
    func addLocationToTask(task: Task, type: String, coordinate: CLLocationCoordinate2D) {
        guard let context = modelContext else { return }
        let newLocation = LocationWrapper(type: type, latitude: coordinate.latitude, longitude: coordinate.longitude)
        task.locations.append(newLocation)
        try? context.save()
    }
    
    var groupedTasks: [String: [Task]] {
        Dictionary(grouping: tasks, by: { $0.subject.uppercased() })
    }
    
    func saveContext(){
        do{
            try modelContext?.save()
            print("Save success! \(tasks.count)")
            fetchTasks()
        }
        catch{
            print("Task save failed: \(error.localizedDescription)")
        }
    }
    func deleteTask(task: Task, modelContext: ModelContext) {
        // Delete from context
        modelContext.delete(task)
        try? modelContext.save()

        // Remove from local tasks list
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks.remove(at: index)
        }

        // No need to modify groupedTasks directly!
        // It will be recomputed from the updated `tasks` array
    }


}
