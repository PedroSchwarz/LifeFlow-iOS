//
//  PlacesGoalsScreen.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 05/01/26.
//

import SwiftUI
import SwiftData

struct PlacesGoalsScreen: View {
    @Environment(\.modelContext) private var modelContext
    
    @FocusState private var focused: Bool
    
    @Query(sort: \PlaceGoal.dueDate, order: .forward) var places: [PlaceGoal]
    
    @State private var place: PlaceGoal? = nil
    @State private var name: String = ""
    @State private var notes: String = ""
    @State private var dueDate: Date = Date()
    @State private var imageData: Data? = nil
    
    let onNavigate: (LifeGoal) -> Void
    
    var body: some View {
        ScrollViewReader { scroll in
            List {
                GoalSubtitle(title: "Track any place you want to visit and/or life in throughout your life.")
                
                ForEach(places) { place in
                    HStack(alignment: .center, spacing: 20) {
                        GoalTimeline(centered: false, color: .places)
                        PlaceItem(place: place)
                    }
                    .swipeActions(edge: .leading) {
                        if let lifeGoal = place.lifeGoal {
                            LifeGoalLinkButton {
                                onNavigate(lifeGoal)
                            }
                        }
                        
                        EditGoalButton {
                            withAnimation {
                                self.place = place
                                scroll.scrollTo("bottom", anchor: .bottom)
                            }
                        }
                    }
                }
                .onDelete { deletePlace(set: $0) }
                .listRowSeparator(.hidden)
                
                HStack(alignment: .top, spacing: 20) {
                    GoalTimeline(centered: true, color: .places)
                    
                    VStack(spacing: 20) {
                        VStack {
                            HStack {
                                TextField("City/State/Country", text: $name)
                                    .textInputAutocapitalization(.words)
                                    .font(.title2)
                                    .focused($focused)
                                
                                Spacer()
                                
                                if self.place != nil {
                                    Button {
                                        self.place = nil
                                    } label: {
                                        Image(systemName: "trash")
                                    }
                                    .buttonStyle(.borderless)
                                    .tint(.red)
                                }
                            }
                            
                            TextField("Notes", text: $notes, axis: .vertical)
                                .textInputAutocapitalization(.sentences)
                                .lineLimit(1...5)
                                .font(.title3)
                                .foregroundStyle(.secondary)
                                .focused($focused)
                        }
                        
                        GoalImagePreview(data: imageData, maxHeight: .infinity)
                        
                        GoalImagePicker(data: imageData) { image in
                            self.imageData = image
                        }
                        
                        DatePicker("Until Date", selection: $dueDate, displayedComponents: .date)
                        
                        Button {
                            if let place = self.place {
                                updatePlace(place)
                            } else {
                                insertPlace()
                            }
                            savePlace()
                        } label: {
                            Image(systemName: "checkmark")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.glassProminent)
                        .tint(.green)
                        .disabled(name.isEmpty)
                    }
                }
                .listRowSeparator(.hidden)
                .id("bottom")
            }
            .listStyle(.plain)
            .scrollIndicators(.hidden)
        }
        .toolbar {
            ToolbarItem(placement: .keyboard) {
                HStack {
                    Spacer()
                    
                    Button {
                        focused.toggle()
                    } label: {
                        Text("Close")
                    }
                }
            }
        }
        .onChange(of: place) { _, value in
            if let place = value {
                self.name = place.name
                self.notes = place.notes
                self.imageData = place.image
                self.dueDate = place.dueDate
            } else {
                resetForm()
            }
        }
        .navigationTitle("Places Goals Timeline")
    }
    
    private func insertPlace() {
        modelContext.insert(
            PlaceGoal(
                name: name,
                notes: notes,
                image: imageData,
                dueDate: dueDate
            )
        )
    }
    
    private func updatePlace(_ place: PlaceGoal) {
        place.name = name
        place.notes = notes
        place.image = imageData
        place.dueDate = dueDate
    }
    
    private func savePlace() {
        do {
            try modelContext.save()
            
            self.place = nil
            resetForm()
        } catch {
            print("Error saving PlaceGoal: \(error)")
        }
    }
    
    private func deletePlace(set: IndexSet) {
        for offset in set {
            do {
                modelContext.delete(places[offset])
                try modelContext.save()
            } catch {
                print("Error while deleting place: \(error)")
            }
        }
    }
    
    private func resetForm() {
        self.name = ""
        self.notes = ""
        self.dueDate = Date()
        self.imageData = nil
    }
}

#Preview {
    PlacesGoalsScreen { _ in }
}
