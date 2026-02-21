//
//  ItineraryExportView.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 21/02/26.
//

import SwiftUI

struct ItineraryExportView: View {
    let itinerary: Itinerary
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Text(itinerary.title)
                    .font(.title.bold())
                
                Text(itinerary.description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            
            ForEach(Array(itinerary.days.enumerated()), id: \.offset) { index, day in
                VStack(alignment: .leading, spacing: 16) {
                    HStack(alignment: .top) {
                        Text(day.title)
                            .font(.subheadline.bold())
                        
                        Spacer()
                        
                        Text("Day \(index + 1)")
                            .font(.caption.bold())
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(.places.opacity(0.2), in: .capsule)
                    }
                    
                    Text("📍 \(day.destination)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    
                    Divider()
                    
                    ForEach(day.activities, id: \.title) { activity in
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: activity.type.symbolName)
                                .frame(width: 20)
                                .foregroundStyle(.primary)
                            
                            VStack(alignment: .leading) {
                                Text(activity.title)
                                    .font(.subheadline.bold())
                                
                                Text(activity.description)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                .padding()
                .background {
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(style: .init(lineWidth: 1))
                        .fill(.primary.opacity(0.2))
                }
            }
            
            HStack {
                Spacer()
                Text("Generated with LifeFlow - Life Goals Builder")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(Color(.systemBackground))
    }
}

#Preview {
    ItineraryExportView(itinerary: .exampleTripToJapan)
}
