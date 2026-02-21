//
//  PlaceMapSheet.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 18/02/26.
//

import SwiftUI
import SwiftData
import MapKit

struct PlaceMapSheet: View {
    private let aiRelevantPlaceService = AIRelevantPlaceService.shared
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    @State private var isFetching: Bool = false
    @State private var hasLoaded = false
    
    @State private var isMovingCamera: Bool = false
    
    @State private var title: String
    @State private var mapItem: MKMapItem?
    @State private var cameraPosition: MapCameraPosition = .automatic
    @State private var lookAroundScene: MKLookAroundScene?
    @State private var searchQuery: String = ""
    @State private var showMoreOptionsSheet: Bool = false
    
    @State private var searchDebounceTask: Task<Void, Never>?
    @State private var lookAroundDebounceTask: Task<Void, Never>?
    
    private var showLookAroundView: Bool {
        isMovingCamera == false && lookAroundScene != nil
    }
    
    let place: PlaceGoal
    
    init(place: PlaceGoal) {
        self.place = place
       _title = State(initialValue: place.name)
    }
    
    var body: some View {
        NavigationStack {
            Group {
                if isFetching {
                    ProgressView()
                } else  {
                    MapReader { proxy in
                        Map(position: $cameraPosition) {
                            if let item = mapItem {
                                Marker(item: item)
                            }
                        }
                        .onMapCameraChange(frequency: .onEnd) { context in
                            guard mapItem != nil else { return }
                            
                            lookAroundDebounceTask?.cancel()
                            
                            lookAroundDebounceTask = Task {
                                try? await Task.sleep(for: .seconds(1))
                                
                                guard !Task.isCancelled else { return }
                                
                                await MainActor.run {
                                    withAnimation(.spring) {
                                        isMovingCamera = false
                                    }
                                }
                                
                                await fetchLookAroundScene(for: context.camera.centerCoordinate)
                            }
                        }
                        .onMapCameraChange(frequency: .continuous) { _ in
                            withAnimation(.spring) {
                                isMovingCamera = true
                            }
                        }
                        .mapStyle(.standard(elevation: .realistic))
                        .mapControls {
                            MapCompass()
                            MapPitchToggle()
                        }
                        .overlay(alignment: .bottomLeading) {
                            VStack(alignment: .leading) {
                                if showLookAroundView {
                                    LookAroundPreview(scene: $lookAroundScene)
                                        .frame(width: 230, height: 140)
                                        .cornerRadius(10)
                                        .transition(.scale(scale: 0.9).combined(with: .opacity))
                                        .animation(.spring, value: showLookAroundView)
                                }
                                
                                if isMovingCamera == false {
                                    Button {
                                        showMoreOptionsSheet = true
                                    } label: {
                                        Label("Generate Itinerary", systemImage: "sparkles")
                                            .frame(maxWidth: .infinity, alignment: .center)
                                    }
                                    .buttonStyle(.glass)
                                    .controlSize(.large)
                                }
                            }
                            .padding(.horizontal, 24)
                        }
                    }
                    .animation(.easeInOut(duration: 0.3), value: lookAroundScene != nil)
                }
            }
            .searchable(text: $searchQuery)
            .toolbar {
                ToolbarItem {
                    Button(role: .close) { dismiss() }
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .onChange(of: searchQuery, { oldValue, newValue in
                Task {
                    await searchAddress(oldValue, newValue)
                }
            })
            .task {
                guard !hasLoaded else { return }
                hasLoaded = true
                await loadAddress()
            }
            .sheet(isPresented: $showMoreOptionsSheet) {
                PlaceItinerarySheet(
                    coordinates: mapItem?.location.coordinate,
                    address: place.mapsAddress,
                    title: title,
                    saveAddress: saveAddress,
                    resetAddress: {
                        Task {
                            await resetAddress()
                        }
                    }
                )
            }
        }
    }
    
    // MARK: - Load Address
    
    private func loadAddress() async {
        await MainActor.run { isFetching = true }
        
        defer { isFetching = false }
        
        if let mapsAddress = place.mapsAddress {
            await requestCoordinates(for: mapsAddress)
        } else {
            do {
                let address = try await aiRelevantPlaceService.generateAddress(for: place.name, with: place.notes)
                await requestCoordinates(for: address)
            } catch {
                await requestCoordinates(for: place.name)
                print("Error generating map address for \(place.name) with notes \(String(describing: place.notes)): \(error.localizedDescription)")
            }
        }
    }
    
    // MARK: - Search Address
    
    private func searchAddress(_ oldValue: String, _ newValue: String) async {
        searchDebounceTask?.cancel()
        
        let trimmedNew = newValue.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedOld = oldValue.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedNew.isEmpty else { return }
        guard trimmedNew != trimmedOld else { return }
        
        searchDebounceTask = Task {
            try? await Task.sleep(for: .seconds(2))
            
            guard !Task.isCancelled else { return }
            
            await MainActor.run { isFetching = true }
            
            defer {
                Task { @MainActor in
                    isFetching = false
                }
            }
            
            await requestCoordinates(for: trimmedNew)
        }
    }
    
    // MARK: - Geocoding
    
    private func requestCoordinates(for address: String) async {
        if let request = MKGeocodingRequest(addressString: address) {
            do {
                let mapItems = try await request.mapItems
                if let item = mapItems.first {
                    await MainActor.run {
                        mapItem = item
                        cameraPosition = .region(
                            .init(
                                center: item.location.coordinate,
                                latitudinalMeters: 1300,
                                longitudinalMeters: 1300
                            )
                        )
                        if let address = item.address {
                            title = address.fullAddress
                        }
                    }
                    await fetchLookAroundScene(for: item.location.coordinate)
                }
            } catch {
                print("Error getting map items: \(error)")
            }
        }
    }
    
    // MARK: - LookAround
    
    private func fetchLookAroundScene(for coordinate: CLLocationCoordinate2D) async {
        let request = MKLookAroundSceneRequest(coordinate: coordinate)
        do {
            let scene = try await request.scene
            await MainActor.run {
                withAnimation { self.lookAroundScene = scene }
            }
        } catch {
            await MainActor.run {
                withAnimation { self.lookAroundScene = nil }
            }
        }
    }
    
    // MARK: - Save Maps Address
    
    private func saveAddress() {
        place.mapsAddress = title
        
        do {
            try modelContext.save()
        } catch {
            print("Error while saving mapsAddress: \(title) with error: \(error)")
        }
    }
    
    // MARK: - Reset Maps Address
    
    private func resetAddress() async {
        place.mapsAddress = nil
        
        do {
            try modelContext.save()
            
            await loadAddress()
        } catch {
            print("Error while resetting mapsAddress with error: \(error)")
        }
    }
}
