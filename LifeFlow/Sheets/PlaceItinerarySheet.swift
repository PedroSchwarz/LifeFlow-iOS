//
//  PlaceItinerarySheet.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 19/02/26.
//

import SwiftUI
import MapKit

struct PlaceItinerarySheet: View {
    @State private var aiItineraryGeneratorService: AIItineraryGeneratorService?
    
    @State private var presentationDetent: PresentationDetent = .medium
    
    @State private var hasAccomodation: Bool = true
    @State private var stayingDuration: Int = 1
    
    @State private var wantsRestaurants: Bool = true
    @State private var wantsSightseeing: Bool = true
    @State private var wantsShopping: Bool = true
    @State private var wantsMovies: Bool = true
    @State private var wantsNightlife: Bool = true
    @State private var wantsOutdoors: Bool = true
    @State private var wantsMuseums: Bool = true
    
    @State private var isGenerating: Bool = false
    
    var coordinates: CLLocationCoordinate2D? = nil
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
        address != nil && coordinates != nil
    }
    
    private var hasGeneratedError: Binding<Bool> {
        .init {
            aiItineraryGeneratorService?.error != nil
        } set: { value in
            if value == false {
                aiItineraryGeneratorService?.error = nil
            }
        }
    }
    
    var body: some View {
        NavigationStack {
            Group {
                if let coordinates = self.coordinates, let itinerary = aiItineraryGeneratorService?.itinerary {
                    ItineraryView(
                        placeCoordinates: coordinates,
                        itinerary: itinerary
                    )
                    .transition(.opacity)
                } else {
                    ScrollViewReader { scrollProxy in
                        Form {
                            if presentationDetent == .large {
                                VStack(spacing: 32) {
                                    Toggle("Accommodation confirmed?", isOn: $hasAccomodation)
                                    
                                    Picker("Trip length (days)", selection: $stayingDuration) {
                                        ForEach(1..<6, id: \.self) {
                                            Text("\($0)")
                                                .tag($0)
                                        }
                                    }
                                    .pickerStyle(.menu)
                                    .tint(.primary)
                                }
                                .padding()
                                .listRowInsets(.horizontal, .zero)
                                .listRowBackground(Color.clear)
                                .glassEffect(in: .rect(cornerRadius: 16))
                                .transition(.opacity)
                                .id("top")
                                
                                Section {
                                    LazyVGrid(columns: .init(repeating: .init(.flexible()), count: 2)) {
                                        AIMicroButton(title: String(localized: ".nightlife", defaultValue: "Nightlife"), color: .career, isSelected: wantsNightlife, onPressed: { wantsNightlife.toggle() })
                                        AIMicroButton(title: String(localized: ".movies", defaultValue: "Movies"), color: .places, isSelected: wantsMovies, onPressed: { wantsMovies.toggle() })
                                        
                                        AIMicroButton(title: String(localized: ".sightseeing", defaultValue: "Sightseeing"), color: .skills, isSelected: wantsSightseeing, onPressed: { wantsSightseeing.toggle() })
                                        AIMicroButton(title: String(localized: ".museums", defaultValue: "Museums"), color: .goods, isSelected: wantsMuseums, onPressed: { wantsMuseums.toggle() })
                                        
                                        AIMicroButton(title: String(localized: ".outdoors", defaultValue: "Outdoors"), color: .financial, isSelected: wantsOutdoors, onPressed: { wantsOutdoors.toggle() })
                                        AIMicroButton(title: String(localized: ".restaurants", defaultValue: "Restaurants"), color: .sunset, isSelected: wantsRestaurants, onPressed: { wantsRestaurants.toggle() })
                                        
                                        AIMicroButton(title: String(localized: ".shopping", defaultValue: "Shopping"), color: .sky, isSelected: wantsShopping, onPressed: { wantsShopping.toggle() })
                                    }
                                } header: {
                                    Text("What would you like to do?")
                                }
                                .listRowInsets(.horizontal, .zero)
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                                .transition(.opacity)
                            } else {
                                Text("Pull up to customize your trip")
                                    .font(.headline)
                                    .transition(.opacity)
                                    .listRowInsets(.horizontal, .zero)
                                    .listRowBackground(Color.clear)
                                    .listRowSeparator(.hidden)
                            }
                            
                            VStack {
                                Button {
                                    saveAddress()
                                } label: {
                                    Text("Save Location")
                                        .frame(maxWidth: .infinity, alignment: .center)
                                }
                                .buttonStyle(.glass)
                                .controlSize(.large)
                                .disabled(canSave == false)
                                
                                Button {
                                    resetAddress()
                                } label: {
                                    Text("Reset Location")
                                        .frame(maxWidth: .infinity, alignment: .center)
                                }
                                .buttonStyle(.glass)
                                .controlSize(.large)
                                .disabled(canReset == false)
                                
                                Button {
                                    withAnimation {
                                        scrollProxy.scrollTo("top", anchor: .top)
                                    }
                                    
                                    Task {
                                        await generateItinerary()
                                    }
                                } label: {
                                    Label("Generate Itinerary", systemImage: "sparkles")
                                        .frame(maxWidth: .infinity, alignment: .center)
                                        .foregroundStyle(.primary)
                                }
                                .buttonStyle(.glass)
                                .controlSize(.large)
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
                            .listRowInsets(.horizontal, .zero)
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                        }
                    }
                    .scrollIndicators(.hidden)
                    .transition(.opacity)
                }
            }
            .navigationTitle("Itinerary")
            .if(address != nil) {
                $0.navigationSubtitle(address!)
            }
            .alert(
                "Oops!",
                isPresented: hasGeneratedError,
                actions: {
                    Button(role: .close) { }
                },
                message: {
                    Text("Unable to generate an itinerary at this time. Please try again later.")
                }
            )
            .overlay {
                if isGenerating {
                    AnimatedMeshGradient()
                        .ignoresSafeArea()
                        .mask {
                            RoundedRectangle(cornerRadius: 44)
                                .stroke(style: .init(lineWidth: 44, lineCap: .round, lineJoin: .round))
                                .blur(radius: 44)
                        }
                        .transition(.opacity)
                }
            }
            .toolbar {
                if aiItineraryGeneratorService?.itinerary != nil {
                    ToolbarItem(placement: .topBarLeading) {
                        Button {
                            aiItineraryGeneratorService?.resetItinerary()
                        } label: {
                            Image(systemName: "chevron.left")
                        }
                    }
                }
            }
            .task(id: address) {
                if coordinates != nil, let address = self.address {
                    let generator = AIItineraryGeneratorService(address: address)
                    self.aiItineraryGeneratorService = generator
                    generator.prewarmModel()
                }
            }
        }
        .interactiveDismissDisabled(isGenerating)
        .presentationDetents([.medium, .large], selection: $presentationDetent)
        .animation(.spring, value: presentationDetent)
        .animation(.spring, value: aiItineraryGeneratorService?.itinerary)
    }
    
    // MARK: - Generate Itinerary
    private func generateItinerary() async {
        await MainActor.run {
            withAnimation {
                isGenerating = true
                presentationDetent = .large
            }
        }
        
        await aiItineraryGeneratorService?.generateItinerary(
            for: stayingDuration,
            hasAccomodation: hasAccomodation,
            wantsNightlife: wantsNightlife,
            wantsMovies: wantsMovies,
            wantsSightseeing: wantsSightseeing,
            wantsMuseums: wantsMuseums,
            wantsOutdoors: wantsOutdoors,
            wantsRestaurants: wantsRestaurants,
            wantsShopping: wantsShopping
        )
        
        await MainActor.run {
            withAnimation {
                isGenerating = false
            }
        }
    }
}

#Preview {
    PlaceItinerarySheet(coordinates: nil, address: "Germany", title: "Germany", saveAddress: { }, resetAddress: { })
}
