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
    
    /// The rendered PDF is cached here instead of being rendered inside `body`,
    /// which previously re-rendered and re-wrote the file on every streamed update.
    @State private var exportedPDF: ExportedPDF?

    var body: some View {
        List {
            VStack(alignment: .leading) {
                if let title = itinerary.title {
                    Text(title)
                        .contentTransition(.opacity)
                        .font(.title3)
                        .bold()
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
                ForEach(days) { plan in
                    DayView(
                        placeCoordinates: placeCoordinates,
                        plan: plan
                    )
                }
                .listRowSeparator(.hidden)
            }
        }
        .listStyle(.plain)
        .scrollIndicators(.hidden)
        .toolbar {
            if let exportedPDF {
                ToolbarItem {
                    ShareLink(item: exportedPDF.url, preview: .init(exportedPDF.title)) {
                        Label("Share Itinerary", systemImage: "square.and.arrow.up")
                    }
                }
            }
        }
        .animation(.easeOut, value: itinerary)
        .task(id: itinerary) {
            await updateExportedPDF()
        }
    }
    
    private func updateExportedPDF() async {
        guard let completed = itinerary.toItinerary() else {
            exportedPDF = nil
            return
        }
        
        // Debounce: while the itinerary is still streaming, a newer update cancels this one
        // so the PDF is only rendered once the content settles.
        try? await Task.sleep(for: .milliseconds(300))
        guard Task.isCancelled == false else { return }
        
        if let url = makeExportPDF(completed) {
            exportedPDF = ExportedPDF(url: url, title: completed.title)
        }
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

private struct ExportedPDF {
    let url: URL
    let title: String
}

private struct DayView: View {
    let placeCoordinates: CLLocationCoordinate2D
    let plan: DayPlan.PartiallyGenerated

    @State private var mapItem: MKMapItem?
    @State private var locationLookupService = LocationLookupService()
    
    /// Grows with the text size so the title and subtitle over the map are not clipped.
    @ScaledMetric private var headerHeight: CGFloat = 200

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
            .frame(height: headerHeight)
            .padding([.horizontal, .top], 4)
            
            if let activities = plan.activities {
                ActivityList(
                    activities: activities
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
    
    var body: some View {
        ForEach(activities) { activity in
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
            .accessibilityElement(children: .combine)
        }
    }
}
