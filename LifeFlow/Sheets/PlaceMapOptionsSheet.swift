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
    let saveAddress: () -> Void
    let resetAddress: () -> Void
    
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
                    saveAddress()
                } label: {
                    Text("Save Address")
                        .frame(maxWidth: .infinity, alignment: .center)
                }
                .buttonStyle(.glass)
                .controlSize(.extraLarge)
                .disabled(title == address)
                
                Button {
                    resetAddress()
                } label: {
                    Text("Reset Address")
                        .frame(maxWidth: .infinity, alignment: .center)
                }
                .buttonStyle(.glass)
                .controlSize(.extraLarge)
                .disabled(address == nil)
                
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
        .presentationDetents([.medium, .large])
    }
}

#Preview {
    PlaceMapOptionsSheet(address: "Germany", title: "Germany", saveAddress: { }, resetAddress: { })
}
