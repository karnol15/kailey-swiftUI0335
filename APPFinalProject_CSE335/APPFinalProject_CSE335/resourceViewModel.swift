//
//  resourceViewModel.swift
//  APPFinalProject_CSE335
//
//  Created by hjagdeep on 4/15/25.
//

import Foundation
import SwiftUI
import SwiftData

class ResourceViewModel: ObservableObject {
    @Published var resources: [Resource] = []
    @Published var newResource = Resource(subject: "", type: "Quiz", link: "")
    @Published var showingResourceDetail: Bool = false
    @Published var selectedType: String = "All"
    
    private var modelContext: ModelContext?
    
    // NEW: allow modelContext to be set after init
    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
        fetchResources()
    }
    
    func fetchResources() {
        guard let context = modelContext else { return }
        let descriptor = FetchDescriptor<Resource>()
        resources = (try? context.fetch(descriptor)) ?? []
    }
    
    init() {
        // modelContext will be injected later
    }
    
    func addResource(subject: String, type: String, link: String) {
        guard let context = modelContext else { return }
        let newResource = Resource(subject: subject, type: type, link: link)
        context.insert(newResource)
        try? context.save()
        fetchResources()
    }
    
    var resourceTypes: [String] {
        ["All", "Quiz", "Video", "Article", "Other"]
    }
    func deleteResource(_ resource: Resource) {
        guard let context = modelContext else { return }
        context.delete(resource)
        try? context.save()
        fetchResources()
    }

    
    var groupedResources: [String: [Resource]] {
        Dictionary(grouping: resources, by: { $0.subject.uppercased() })
    }
    
}
