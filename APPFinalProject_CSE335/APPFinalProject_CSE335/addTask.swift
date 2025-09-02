//
//  addTask.swift
//  APPFinalProject_CSE335
//
//  Created by Kailey Arnold on 3/19/25.
//

import Foundation
import SwiftUI
import CoreLocation
import MapKit
import SwiftData


//updated code that uses swiftdata
struct TaskListView: View {
    @EnvironmentObject private var vm: TaskViewModel
    
    var body: some View{
        NavigationStack{
            List{
//                if(vm.groupedTasks.keys.isEmpty){
//                    Text("Add a task to begin!")
//                }
                ForEach(vm.groupedTasks.keys.sorted(), id: \.self){ subject in
                    Section(header: Text(subject)) {
                        let tasks = vm.groupedTasks[subject]!.sorted(by: { $0.dueDate < $1.dueDate })

                        ForEach(tasks) { task in
                            NavigationLink(destination: TaskDetailView(task: task)) {
                                TaskRowView(task: task) {
                                    vm.toggleComplete(task: task)
                                } onEdit: {
                                    vm.selectedTask = task
                                    vm.showingAddSheet = true
                                }
                            }
                        }
                        .onDelete { indexSet in
                            let tasksToDelete = indexSet.map { tasks[$0] }
                            for task in tasksToDelete {
                                vm.deleteTask(task: task, modelContext: vm.modelContext!)
                            }
                        }
                    }

                }
            }
            .navigationTitle("Tasks")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Add") {
                        vm.selectedTask = Task(name: "", subject: "", about: nil, dueDate: Date())
                        vm.showingAddSheet = true
                    }
                }
            }

        }
        .sheet(isPresented: $vm.showingAddSheet){
            if let task = vm.selectedTask{
                TaskDetailView(task: task)
            }
        }
    }
}


struct TaskSelectionView: View{
    @EnvironmentObject private var mapvm: mapViewModel
    @EnvironmentObject private var taskvm: TaskViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    
    var body: some View{
        VStack{
            Text("Select Tasks")
                .font(.headline)
                .padding()
            
            List(taskvm.tasks){ task in
                HStack{
                    Button(action: {
                        if mapvm.selectedTasks[task.id] != nil{
                            mapvm.selectedTasks.removeValue(forKey: task.id)
                        } else{
                            mapvm.selectedTasks[task.id] = task
                        }
                    }){
                        Image(systemName: mapvm.selectedTasks[task.id] != nil ?
                              "checkmark.circle.fill" : "circle")
                        .foregroundStyle(mapvm.selectedTasks[task.id] != nil ? .purple : .gray)
                    }
                    .buttonStyle(BorderlessButtonStyle())
                    
                    Text(task.name)
                }
            }
            
            Picker("Location Type", selection: $mapvm.locationType){
                ForEach(locationTypes, id: \.self) { type in
                    Text(type)
                }
            }
            
            Button("Save Location to Selected Tasks"){
                if let pin = mapvm.locationPin{
                    for task in mapvm.selectedTasks.values{
                        let newLocation = LocationWrapper(
                            type: mapvm.locationType,
                            latitude: pin.coordinate.latitude,
                            longitude: pin.coordinate.longitude
                        )
                        task.locations.append(newLocation)
                       // try? taskvm.modelContext!.save()
                        try? modelContext.save()

                    }
                    dismiss()
                }
            }
            .fontWeight(.semibold)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    .padding()
        }
    }
}


//UPDATED THAT USES SWIFTDATAA
struct TaskDetailView: View {
    @Bindable var task: Task
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var taskVM: TaskViewModel
    
    @State private var selectedLocationType = "Study"
    @State private var mapRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 33.424564, longitude: -111.928001),
        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
    )
    
    var filteredLocations: [LocationWrapper]{
        task.locations.filter{ $0.type == selectedLocationType }
    }
    
    var body: some View{
        NavigationStack{
            Form{
                Section(header: Text("Task Name: ")){
                    TextField("Enter task name", text: $task.name)
                }
                
                Section(header: Text("Subject: ")){
                    TextField("Enter subject: ", text: $task.subject)
                        .onChange(of: task.subject){_, newValue in
                            task.subject = newValue.uppercased()
                        }
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                Section(header: Text("About (Optional)")){
                    TextField("Enter details: ", text: Binding(
                        get: {task.about ?? ""},
                        set: {task.about = $0.isEmpty ? nil : $0 }
                    ))
                }
                Section(header: Text("Due Date: ")){
                    DatePicker("Select Date", selection: $task.dueDate, displayedComponents: .date)
                }
                Section{
                    Toggle("Completed", isOn: $task.isCompleted)
                }
                Section(header: Text("Location")){
                    Picker("Location Type: ", selection: $selectedLocationType){
                        ForEach(locationTypes, id: \.self){ type in
                            Text(type)
                        }
                    }
                    
                    Map(coordinateRegion: $mapRegion, interactionModes: .all)
                        .frame(height: 200)
                        .onTapGesture {
                            let newLocation = LocationWrapper(type: selectedLocationType, latitude: mapRegion.center.latitude, longitude: mapRegion.center.longitude)
                            task.locations.append(newLocation)
                        }
                    if(task.locations.isEmpty){
                        Text("No Locations Added Yet.")
                            .font(.caption)
                    }else{
                        ForEach(filteredLocations){ location in
                            Text("\(location.type): \(location.latitude, specifier:"%.4f"), \(location.longitude, specifier:"%.4f")")
                                .font(.caption)
                        }
                    }
                }
            }
            .navigationTitle("Task Details")
            .toolbar{
                ToolbarItem(placement: .cancellationAction){
                    Button("Cancel"){
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction){
                    Button("Save"){
                        taskVM.addTask(name: task.name, subject: task.subject, about: task.about, dueDate: task.dueDate)
                        taskVM.saveContext()
                        dismiss()
                    }
                    .disabled(task.name.isEmpty || task.subject.isEmpty)
                }
            }
        }
    }
}


struct TaskRowView: View {
    var task: Task
    var onToggleComplete: () -> Void
    var onEdit: () -> Void

    var body: some View {
        HStack {
            Button(action: onToggleComplete) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(task.isCompleted ? .purple : .gray)
            }
            .buttonStyle(BorderlessButtonStyle())

            Button(action: onEdit) {
                VStack(alignment: .leading) {
                    Text(task.name)
                        .strikethrough(task.isCompleted, color: .gray)
                        .foregroundColor(task.isCompleted ? .gray : .primary)
                    
                    Text("Due: \(task.dueDate, style: .date)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    if let location = task.locations.first {
                        Text("Location: \(location.latitude, specifier: "%.4f"), \(location.longitude, specifier: "%.4f")")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    } else {
                        Text("No location set")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
    }
}




