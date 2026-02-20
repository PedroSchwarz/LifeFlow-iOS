//
//  PlaceMapOptionsSheet.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 19/02/26.
//

import SwiftUI

struct PlaceMapOptionsSheet: View {
    @State private var presentationDetent: PresentationDetent = .medium
    @State private var hotelBooked: Bool = false
    @State private var stayingDuration: Int = 1
    @State private var wantsRestaurants: Bool = false
    @State private var wantsLandmarks: Bool = false
    @State private var wantsShoppingCentres: Bool = false
    @State private var wantsCinemas: Bool = false
    @State private var wantsBars: Bool = false
    @State private var wantsParks: Bool = false
    @State private var wantsMuseums: Bool = false
    
    
    let address: String?
    let title: String
    let saveAddress: () -> Void
    let resetAddress: () -> Void
    
    private var canSave: Bool {
        title != address
    }
    
    private var canReset: Bool {
        address != nil
    }
    
    private var canGenerate: Bool {
        address != nil
    }
    
    var body: some View {
        NavigationStack {
            Form {
                if presentationDetent == .large {
                    Toggle("Hotel booked?", isOn: $hotelBooked)
                    
                    Picker("Staying how many days?", selection: $stayingDuration) {
                        ForEach(1..<366, id: \.self) {
                            Text("\($0)")
                                .tag($0)
                        }
                    }
                    .pickerStyle(.automatic)
                    .transition(.opacity)
                    
                    Section {
                        LazyVGrid(columns: .init(repeating: .init(.flexible()), count: 2)) {
                            AIMicroButton(title: "Bars", color: .career, isSelected: wantsBars, onPressed: { wantsBars.toggle() })
                            AIMicroButton(title: "Cinemas", color: .places, isSelected: wantsCinemas, onPressed: { wantsCinemas.toggle() })
                            
                            AIMicroButton(title: "Landmarks", color: .skills, isSelected: wantsLandmarks, onPressed: { wantsLandmarks.toggle() })
                            AIMicroButton(title: "Museums", color: .goods, isSelected: wantsMuseums, onPressed: { wantsMuseums.toggle() })
                            
                            AIMicroButton(title: "Parks", color: .financial, isSelected: wantsParks, onPressed: { wantsParks.toggle() })
                            AIMicroButton(title: "Restaurants", color: .sunset, isSelected: wantsRestaurants, onPressed: { wantsRestaurants.toggle() })
                            
                            AIMicroButton(title: "Shopping Centres", color: .sky, isSelected: wantsShoppingCentres, onPressed: { wantsShoppingCentres.toggle() })
                        }
                    } header: {
                        Text("Places of Interest")
                    }
                    .listRowBackground(Color.clear)
                    .transition(.opacity)
                } else {
                    Text("Scroll Up for More Options")
                        .font(.headline)
                        .transition(.opacity)
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                }
                
                Spacer()
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                
                VStack {
                    Button {
                        saveAddress()
                    } label: {
                        Text("Save Address")
                            .frame(maxWidth: .infinity, alignment: .center)
                    }
                    .buttonStyle(.glass)
                    .controlSize(.extraLarge)
                    .disabled(canSave == false)
                    
                    Button {
                        resetAddress()
                    } label: {
                        Text("Reset Address")
                            .frame(maxWidth: .infinity, alignment: .center)
                    }
                    .buttonStyle(.glass)
                    .controlSize(.extraLarge)
                    .disabled(canReset == false)
                    
                    Button {
                        
                    } label: {
                        Label("Generate Itinerary", systemImage: "sparkles")
                            .frame(maxWidth: .infinity, alignment: .center)
                    }
                    .buttonStyle(.glass)
                    .controlSize(.extraLarge)
                    .disabled(canGenerate == false)
                    .overlay {
                        if canGenerate {
                            AnimatedMeshGradient()
                                .allowsHitTesting(false)
                                .mask {
                                    Capsule()
                                        .stroke(style: .init(lineWidth: 3))
                                        .blur(radius: 2)
                                }
                                .transition(.opacity.animation(.linear))
                                .clipShape(.capsule)
                        }
                    }
                    .compositingGroup()
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            }
            .scrollIndicators(.hidden)
            .navigationTitle("Options")
            .if(address != nil) {
                $0.navigationSubtitle(address!)
            }
        }
        .presentationDetents([.medium, .large], selection: $presentationDetent)
    }
}

#Preview {
    PlaceMapOptionsSheet(address: "Germany", title: "Germany", saveAddress: { }, resetAddress: { })
}
