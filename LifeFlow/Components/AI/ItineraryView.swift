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
                Text(itinerary.title)
                    .contentTransition(.opacity)
                    .font(.title3)
                    .fontWeight(.bold)
                
                Text(itinerary.description)
                    .contentTransition(.opacity)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .listRowSeparator(.hidden)
            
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
        .toolbar {
            if let pdf = makeExportPDF() {
                ToolbarItem {
                    ShareLink(item: pdf, preview: .init(itinerary.title)) {
                        Label("Share Itinerary", systemImage: "square.and.arrow.up")
                    }
                }
            }
        }
        .animation(.easeOut, value: itinerary)
    }
    
    // MARK: - Export as PDF
    
    private func makeExportPDF() -> URL? {
        let renderer = ImageRenderer(content: ItineraryExportView(itinerary: itinerary))
        renderer.proposedSize = .init(width: 390, height: nil)
        
        let url = URL.temporaryDirectory.appending(path: "\(itinerary.title).pdf")
        
        renderer.render { size, context in
            var box = CGRect(origin: .zero, size: size)
            guard let pdf = CGContext(url as CFURL, mediaBox: &box, nil) else { return }
            
            pdf.beginPDFPage(nil)
            context(pdf)
            pdf.endPDFPage()
            pdf.closePDF()
        }
        
        return url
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
