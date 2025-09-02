//
//  resourceInfo.swift
//  APPFinalProject_CSE335
//
//  Created by Kailey Arnold on 3/19/25.
//

import Foundation
import SwiftUI

struct ResourceDetailPage: View {
    var resources: [Resource] // Store all resources for the subject
    var resource: Resource
    @State private var selectedType: String = "All"
    
    let resourceTypes = ["All", "Quiz", "Video", "Article", "Other"]
    
    var filteredResources: [Resource] {
        if selectedType == "All" {
            return resources // Use all resources for this subject
        } else {
            return resources.filter { $0.type == selectedType }
        }
    }

    var body: some View {
        VStack {
            Text(resource.subject)
                .font(.largeTitle)
                .padding()
            
            Text("Link: \(resource.link)")
                .foregroundColor(.blue)
                .underline()
            
            HStack {
                ForEach(resourceTypes, id: \.self) { type in
                    Button(type) {
                        selectedType = type
                    }
                    .padding()
                    .background(selectedType == type ? Color.blue : Color.gray)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                }
            }

            // Show resources filtered by type
            List(filteredResources) { filteredResource in
                VStack(alignment: .leading) {
                    Text(filteredResource.subject)
                    Text(filteredResource.link)
                        .foregroundColor(.blue)
                        .underline()
                }
            }
        }
        .navigationTitle("Resource Details")
        .padding()
    }
}
