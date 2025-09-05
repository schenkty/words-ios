//
//  Coordinate.swift
//  Words
//
//  Created by Ty Schenk on 2/10/25.
//

import CoreLocation

struct Coordinate: Codable, Identifiable, Hashable {
    var lat: Double
    var lng: Double
    
    var id: String {
        "\(lat)-\(lng)"
    }
    
    func toMapLocation() -> CLLocationCoordinate2D {
        .init(latitude: lat, longitude: lng)
    }
    
    func distance(to coordinate: Coordinate) -> Double {
        let startLocation = toCoreLocation()
        let endLocation = coordinate.toCoreLocation()
        let distanceInMeters = startLocation.distance(from: endLocation)
        return distanceInMeters / 1000.0 // Convert meters to kilometers
    }
    
    private func toCoreLocation() -> CLLocation {
        CLLocation(latitude: lat, longitude: lng)
    }
}
