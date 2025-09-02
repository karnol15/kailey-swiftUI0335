//
//  addResource.swift
//  APPFinalProject_CSE335
//
//  Created by Kailey Arnold on 3/19/25.
//

import Foundation
import SwiftUI
import SwiftData

//new updated code that uses swiftdata
struct ResourceListView: View {
    @EnvironmentObject private var vm: ResourceViewModel
    
    var body: some View{
        NavigationStack{
            List{
                ForEach(vm.groupedResources.keys.sorted(), id: \.self){ subject in
                    Section(header: Text(subject)){
                        ForEach(vm.groupedResources[subject]!){ resource in
                            NavigationLink(destination: ResourceDetailPage(resources: vm.groupedResources[subject]!, resource: resource)){
                                Text("\(resource.type): \(resource.link)")
                            }
                        }
                        .onDelete { indexSet in
                            let subjectResources = vm.groupedResources[subject]!
                            indexSet.forEach { index in
                                let resourceToDelete = subjectResources[index]
                                vm.deleteResource(resourceToDelete)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Resources")
            .toolbar{
                ToolbarItem(placement: .topBarTrailing){
                    Button("Add"){
                        vm.newResource = Resource(subject: "", type: "Quiz", link: "")
                        vm.showingResourceDetail = true
                    }
                }
            }
            .sheet(isPresented: $vm.showingResourceDetail) {
                ResourceDetailView(resource: $vm.newResource)
                    .environmentObject(vm)
            }

        }
    }
}

//updated swiftdata code
struct ResourceDetailView: View {
     @Binding var resource: Resource
    @EnvironmentObject var vm: ResourceViewModel
    @Environment(\.dismiss) private var dismiss
   // @EnvironmentObject var vm: ResourceViewModel
    
    let resourceTypes = ["Quiz", "Video", "Article", "Other"]
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                TextField("Subject", text: $resource.subject)
                    .onChange(of: resource.subject) { newValue in
                        resource.subject = newValue.uppercased()
                    }
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding(.horizontal)

                TextField("Link", text: $resource.link)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding(.horizontal)

                HStack {
                    ForEach(resourceTypes, id: \.self) { type in
                        Button(type) {
                            resource.type = type
                        }
                        .padding()
                        .background(resource.type == type ? Color.blue : Color.gray)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                    }
                }
                .padding(.horizontal)

                Spacer()
            }
            .navigationTitle("Add Resource")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        vm.addResource(subject: resource.subject, type: resource.type, link: resource.link)
                        dismiss()
                    }
                    .disabled(resource.subject.isEmpty || resource.link.isEmpty)
                }
            }
        }
    }
}



