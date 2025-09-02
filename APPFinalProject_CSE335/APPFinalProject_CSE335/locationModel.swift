//
//  locationModel.swift
//  APPFinalProject_CSE335
//
//  Created by hjagdeep on 4/15/25.
//
import Foundation
import SwiftUI
import MapKit
import SwiftData


struct Location: Identifiable {
    var id = UUID()
    var coordinate: CLLocationCoordinate2D
    var label: String
}

@Model
final class LocationWrapper {
    var type: String
    var latitude: Double
    var longitude: Double

    init(type: String, latitude: Double, longitude: Double) {
        self.type = type
        self.latitude = latitude
        self.longitude = longitude
    }
}
