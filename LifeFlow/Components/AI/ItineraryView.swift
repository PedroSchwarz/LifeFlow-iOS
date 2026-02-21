/*
See the LICENSE.txt file for this sample’s licensing information.

Abstract:
A SwiftUI view for rendering each day's suggested events.
*/

import FoundationModels
import SwiftUI
import MapKit

struct ItineraryView: View {
    let placeCoordinates: CLLocationCoordinate2D
    let itinerary: Itinerary

    var body: some View {
        List {
            VStack(alignment: .leading) {
                // MARK: - [CODE-ALONG] Chapter 4.2.2: Update to unwrap all PartiallyGenerated types
                Text(itinerary.title)
                    .contentTransition(.opacity)
                    .font(.title3)
                    .fontWeight(.bold)
                
                // MARK: - [CODE-ALONG] Chapter 4.2.2: Update to unwrap all PartiallyGenerated types
                Text(itinerary.description)
                    .contentTransition(.opacity)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .listRowSeparator(.hidden)
            
            // MARK: - [CODE-ALONG] Chapter 4.2.2: Update to unwrap all PartiallyGenerated types
            ForEach(itinerary.days, id: \.title) { plan in
                DayView(
                    placeCoordinates: placeCoordinates,
                    plan: plan
                )
            }
            .listRowSeparator(.hidden)
        }
        .listStyle(.plain)
        .scrollIndicators(.hidden)
        .animation(.easeOut, value: itinerary)
    }
}

private struct DayView: View {
    let placeCoordinates: CLLocationCoordinate2D
    let plan: DayPlan

    @State private var mapItem: MKMapItem?
    @State private var locationLookupService = LocationLookupService()

    var body: some View {
        LazyVStack(alignment: .leading, spacing: 16) {
            ZStack(alignment: .bottom) {
                ItineraryMapView(
                    placeCoordinates: placeCoordinates,
                    mapItem: mapItem
                )
                .task(id: plan.destination) {
                    guard !plan.destination.isEmpty else { return }
                    
                    if let fetchedItem = await locationLookupService.mapItem(atLocation: plan.destination) {
                        self.mapItem = fetchedItem
                    }
                }
                
                VStack(alignment: .leading) {
                    Text(plan.title)
                            .contentTransition(.opacity)
                            .font(.headline)

                        Text(plan.subtitle)
                            .contentTransition(.opacity)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .blurredBackground()
            }
            .clipShape(.rect(cornerRadius: 12))
            .frame(maxWidth: .infinity)
            .frame(height: 200)
            .padding([.horizontal, .top], 4)
            
            ActivityList(activities: plan.activities)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)
        }
        .padding(.bottom)
        .geometryGroup()
        .animation(.easeInOut, value: plan)
        .glassEffect(in: .rect(cornerRadius: 12))
    }
      
}

private struct ActivityList: View {
    // MARK: - [CODE-ALONG] Chapter 4.2.1: Update to accept PartiallyGenerated type
    let activities: [Activity]
    
    var body: some View {
        ForEach(activities, id: \.title) { activity in
            HStack(alignment: .top, spacing: 12) {
                    ActivityIcon(symbolName: activity.type.symbolName)
                VStack(alignment: .leading) {
                    Text(activity.title)
                        .contentTransition(.opacity)
                        .font(.headline)
                    Text(activity.description)
                        .contentTransition(.opacity)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}
