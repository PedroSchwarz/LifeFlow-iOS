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
    let itinerary: Itinerary.PartiallyGenerated

    var body: some View {
        ScrollViewReader { scrollProxy in
            List {
                VStack(alignment: .leading) {
                    if let title = itinerary.title {
                        Text(title)
                            .contentTransition(.opacity)
                            .font(.title3)
                            .fontWeight(.bold)
                    }
                    
                    if let description = itinerary.description {
                        Text(description)
                            .contentTransition(.opacity)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .listRowSeparator(.hidden)
                
                if let days = itinerary.days {
                    ForEach(days, id: \.title) { plan in
                        DayView(
                            placeCoordinates: placeCoordinates,
                            plan: plan,
                            scrollProxy: scrollProxy
                        )
                    }
                    .listRowSeparator(.hidden)
                }
                
                Rectangle()
                    .fill(Color.clear)
                    .frame(height: 16)
                    .listRowSeparator(.hidden)
                    .id("bottom")
            }
            .listStyle(.plain)
            .scrollIndicators(.hidden)
        }
        .toolbar {
            if let completed = itinerary.toItinerary(), let pdf = makeExportPDF(completed) {
                ToolbarItem {
                    ShareLink(item: pdf, preview: .init(completed.title)) {
                        Label("Share Itinerary", systemImage: "square.and.arrow.up")
                    }
                }
            }
        }
        .animation(.easeOut, value: itinerary)
    }
    
    // MARK: - Export as PDF
    
    private func makeExportPDF(_ itinerary: Itinerary) -> URL? {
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
    let plan: DayPlan.PartiallyGenerated
    let scrollProxy: ScrollViewProxy

    @State private var mapItem: MKMapItem?
    @State private var locationLookupService = LocationLookupService()

    var body: some View {
        LazyVStack(alignment: .leading, spacing: 16) {
            ZStack(alignment: .bottom) {
                if let destination = plan.destination {
                    ItineraryMapView(
                        placeCoordinates: placeCoordinates,
                        mapItem: mapItem
                    )
                    .task(id: destination) {
                        guard !destination.isEmpty else { return }
                        
                        if let fetchedItem = await locationLookupService.mapItem(atLocation: destination) {
                            self.mapItem = fetchedItem
                        }
                    }
                }
                
                VStack(alignment: .leading) {
                    if let title = plan.title {
                        Text(title)
                            .contentTransition(.opacity)
                            .font(.headline)
                    }

                    if let subtitle = plan.subtitle {
                        Text(subtitle)
                            .contentTransition(.opacity)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .blurredBackground()
            }
            .clipShape(.rect(cornerRadius: 12))
            .frame(maxWidth: .infinity)
            .frame(height: 200)
            .padding([.horizontal, .top], 4)
            
            if let activities = plan.activities {
                ActivityList(
                    activities: activities,
                    scrollProxy: scrollProxy
                )
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)
            }
        }
        .padding(.bottom)
        .geometryGroup()
        .animation(.easeInOut, value: plan)
        .glassEffect(in: .rect(cornerRadius: 12))
    }
      
}

private struct ActivityList: View {
    let activities: [Activity].PartiallyGenerated
    let scrollProxy: ScrollViewProxy
    
    var body: some View {
        ForEach(activities, id: \.title) { activity in
            HStack(alignment: .top, spacing: 12) {
                if let type = activity.type {
                    ActivityIcon(symbolName: type.symbolName)
                }
                
                VStack(alignment: .leading) {
                    if let title = activity.title {
                        Text(title)
                            .contentTransition(.opacity)
                            .font(.headline)
                    }
                    
                    if let description = activity.description {
                        Text(description)
                            .contentTransition(.opacity)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .onAppear {
                withAnimation {
                    scrollProxy.scrollTo("bottom", anchor: .top)
                }
            }
        }
    }
}
