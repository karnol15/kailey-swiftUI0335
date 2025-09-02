//
//  mapViewModel.swift
//  APPFinalProject_CSE335
//
//  Created by hjagdeep on 4/15/25.
//

import Foundation
import SwiftUI
import MapKit
import SwiftData

class mapViewModel: ObservableObject{
    @Published var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 33.424564, longitude: -111.928001),
        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
    )
    
    @Published var searchText: String = ""
    @Published var locationPin: Location? = nil
    @Published var showTaskPicker = false
    @Published var selectedTasks: [UUID: Task] = [:]
    @Published var locationType: String = "Study"
    
    func searchLocation(){
        guard !searchText.isEmpty
        else{
            return
        }
        
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = searchText
        
        let search = MKLocalSearch(request: request)
        search.start{ [weak self] response, error in
            guard let response = response, error == nil else{
                print("Error: \(error?.localizedDescription ?? "Unknown Error" )")
                return
            }
            
            if let firstItem = response.mapItems.first{
                self?.region.center = firstItem.placemark.coordinate
                self?.locationPin = Location(coordinate: firstItem.placemark.coordinate, label: self?.searchText ?? "")
            }
        }
    }
}
