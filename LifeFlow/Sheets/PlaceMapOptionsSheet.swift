//
//  PlaceMapOptionsSheet.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 19/02/26.
//

import SwiftUI

struct PlaceMapOptionsSheet: View {
    
    let address: String?
    let title: String
    let onSaveAddress: () -> Void
    
    var body: some View {
        NavigationStack {
            VStack {
                if let mapsAddress = address {
                    Text("Current Address: **\(mapsAddress)**")
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Button {
                    onSaveAddress()
                } label: {
                    Text("Save Address")
                        .frame(maxWidth: .infinity, alignment: .center)
                }
                .buttonStyle(.glass)
                .controlSize(.extraLarge)
                .disabled(title == address)
                
                Button {
                    
                } label: {
                    Label("Generate Itinerary", systemImage: "sparkles")
                        .frame(maxWidth: .infinity, alignment: .center)
                }
                .buttonStyle(.glass)
                .controlSize(.extraLarge)
                .disabled(address == nil)
            }
            .padding()
            .navigationTitle("More Options")
        }
        .presentationDetents([.medium, .fraction(0.4)])
    }
}

#Preview {
    PlaceMapOptionsSheet(address: "Germany", title: "Germany", onSaveAddress: { })
}
