//
//  maps.swift
//  APPFinalProject_CSE335
//
//  Created by Kailey Arnold on 3/19/25.
//

import Foundation
import SwiftUI
import MapKit

import SwiftData


//uPDATED SWIFTDATA CODE

struct MapView: View {
    @EnvironmentObject private var mapvm: mapViewModel
    @EnvironmentObject private var taskvm: TaskViewModel
    
    var body: some View {
        VStack {
            HStack(spacing: 8) {
                TextField("Search for locations", text: $mapvm.searchText)
                    .padding(12)
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                
                Button(action: mapvm.searchLocation) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 20))
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .clipShape(Circle())
                }
                .buttonStyle(PlainButtonStyle())
            }
            .padding(.horizontal)
            
            Map(coordinateRegion: $mapvm.region, annotationItems: mapvm.locationPin != nil ? [mapvm.locationPin!] : []) { location in
                MapPin(coordinate: location.coordinate, tint: .purple)
            }
            .ignoresSafeArea()
            
            Button(action: {
                mapvm.showTaskPicker = true
            }) {
                Text("Add Location to Task")
                    .font(.headline)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    .padding(.horizontal)
            }
            .padding(.bottom, 10)
        }
        .sheet(isPresented: $mapvm.showTaskPicker) {
            TaskSelectionView()
                .environmentObject(mapvm)
                .environmentObject(taskvm)
        }
    }
}
