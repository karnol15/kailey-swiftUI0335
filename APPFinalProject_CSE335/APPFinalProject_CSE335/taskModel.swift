//
//  taskModel.swift
//  APPFinalProject_CSE335
//
//  Created by hjagdeep on 4/15/25.
//
import Foundation
import SwiftUI
import CoreLocation
import MapKit
import SwiftData

@Model
final class Task: Identifiable {
    var id: UUID
    var name: String
    var subject: String
    var about: String?   // Optional field
    var dueDate: Date
    var isCompleted: Bool
    var locationLatitude: Double?   // Optional field
    var locationLongitude: Double?  // Optional field
    
    @Relationship(deleteRule: .cascade)
    var locations: [LocationWrapper] = []

    init(name: String, subject: String, about: String? = nil, dueDate: Date, isCompleted: Bool = false) {
        self.id = UUID()     // id is automatically unique
        self.name = name
        self.subject = subject
        self.about = about
        self.dueDate = dueDate
        self.isCompleted = isCompleted
    }

    // Helper for coordinate
    var location: CLLocationCoordinate2D? {
        get {
            guard let lat = locationLatitude, let lon = locationLongitude
            else{
                return nil
            }
            return CLLocationCoordinate2D(latitude: lat, longitude: lon)
        }
        set {
            locationLatitude = newValue?.latitude
            locationLongitude = newValue?.longitude
        }
    }
}
