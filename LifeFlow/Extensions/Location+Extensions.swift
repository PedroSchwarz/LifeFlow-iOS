//
//  Location+Extensions.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 18/02/26.
//

import Foundation
import CoreLocation

extension CLLocationCoordinate2D {
    
    func distance(to other: CLLocationCoordinate2D) -> CLLocationDistance {
        let loc1 = CLLocation(latitude: latitude, longitude: longitude)
        let loc2 = CLLocation(latitude: other.latitude, longitude: other.longitude)
        return loc1.distance(from: loc2)
    }
}
