/*
See the LICENSE.txt file for this sample’s licensing information.

Abstract:
A SwiftUI view that renders a Landmark location on a map.
*/

import SwiftUI
import MapKit

struct ItineraryMapView: View {
    @State private var cameraPosition: MapCameraPosition = .automatic
    
    let placeCoordinates: CLLocationCoordinate2D
    let mapItem: MKMapItem?
    
    init(placeCoordinates: CLLocationCoordinate2D, mapItem: MKMapItem?) {
        self.placeCoordinates = placeCoordinates
        self.mapItem = mapItem
        
        _cameraPosition = .init(initialValue: .region(
            .init(
                center: .init(
                    latitude: placeCoordinates.latitude,
                    longitude: placeCoordinates.longitude
                ),
                latitudinalMeters: 500,
                longitudinalMeters: 500
            )
        ))
    }

    var body: some View {
        Map(position: $cameraPosition, interactionModes: []) {
            if let item = mapItem {
                if let address = item.address?.fullAddress {
                    Annotation(address, coordinate: item.location.coordinate) {
                        Image(systemName: "mappin.circle.fill")
                            .font(.title)
                    }
                }
            }
        }
        .onChange(of: mapItem) { oldValue, newValue in
            if let item = newValue {
                self.cameraPosition = .region(
                    .init(
                        center: .init(
                            latitude: item.location.coordinate.latitude,
                            longitude: item.location.coordinate.longitude
                        ),
                        latitudinalMeters: 100,
                        longitudinalMeters: 100
                    )
                )
            }
        }
    }
}
