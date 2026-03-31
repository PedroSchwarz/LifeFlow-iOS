//
//  PlacesGoalsScreen.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 05/01/26.
//

import SwiftUI
import SwiftData
import MapKit

struct PlacesGoalsScreen: View {
    @Environment(\.modelContext) private var modelContext
    
    @FocusState private var focused: Bool
    
    @Query(sort: \PlaceGoal.dueDate, order: .forward) var places: [PlaceGoal]
    
    @Bindable private var subscriptionService = SubscriptionsService.shared
    
    @State private var place: PlaceGoal? = nil
    @State private var name: String = ""
    @State private var notes: String = ""
    @State private var dueDate: Date = Date()
    @State private var imageData: Data? = nil
    
    private var sortedPlaces: [PlaceGoal] {
        if subscriptionService.isPremium { return places }
        else { return Array(places.prefix(3)) }
    }
    
    private var remainingGoals: [PlaceGoal] {
        if places.count > 3 {
            return Array(places[3...places.count - 1])
        } else {
            return []
        }
    }
    
    private var showLockedGoals: Bool {
        subscriptionService.isPremium == false && remainingGoals.isEmpty == false
    }
    
    private var hasReachedLimit: Bool {
        if place != nil { return false }
        if subscriptionService.isPremium { return false }
        else { return places.count >= 3 }
    }
    
    let animation: Namespace.ID
    let onNavigate: (LifeGoal) -> Void
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            Circle()
                .fill(.places.opacity(0.3))
                .frame(width: 400, height: 400)
                .blur(radius: 50)
                .offset(x: -150, y: -150)
                .ignoresSafeArea(edges: [.top])
            
            ScrollViewReader { scroll in
                List {
                    GoalSubtitle(title: String(localized: ".places.title", defaultValue: "Keep track of every place you dream of visiting or living in."))
                    
                    MicroGoalPaywallLink(currentCount: sortedPlaces.count, goalName: String(localized: ".places", defaultValue: "Places"))
                    
                    ForEach(sortedPlaces) { place in
                        HStack(alignment: .center, spacing: 20) {
                            GoalTimeline(centered: false, color: .places)
                            PlaceItem(place: place, isLocked: false)
                                .matchedTransitionSource(id: place.lifeGoal?.id ?? UUID(), in: animation)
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
                                    scroll.scrollTo("bottom", anchor: .top)
                                }
                            }
                        }
                    }
                    .onDelete { deletePlace(set: $0) }
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    
                    if place != nil {
                        MicroDivider()
                    }
                    
                    HStack(alignment: .top, spacing: 20) {
                        GoalTimeline(centered: true, color: .places)
                        
                        VStack(spacing: 16) {
                            HStack {
                                TextField("Name", text: $name)
                                    .textInputAutocapitalization(.words)
                                    .font(.title2)
                                    .focused($focused)
                                
                                Spacer()
                                
                                if self.place != nil {
                                    Button {
                                        withAnimation {
                                            self.place = nil
                                        }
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
                            
                            GoalImagePreview(data: imageData, maxHeight: .infinity)
                            
                            GoalImagePicker(data: imageData) { image in
                                self.imageData = image
                            }
                            
                            DatePicker("Target Date", selection: $dueDate, displayedComponents: .date)
                            
                            Button {
                                let generator = UIImpactFeedbackGenerator(style: .medium)
                                generator.impactOccurred()
                                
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
                            .buttonStyle(.glass)
                            .tint(.green)
                            .disabled(name.isEmpty)
                        }
                    }
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .id("bottom")
                    .disabled(hasReachedLimit)
                    
                    if showLockedGoals {
                        Section {
                            LazyVGrid(columns: .init(repeating: .init(.flexible(), spacing: 16, alignment: .top), count: 2), spacing: 16) {
                                ForEach(remainingGoals) { place in
                                    PlaceItem(place: place, isLocked: true)
                                }
                            }
                            .padding(.bottom, 20)
                        } header: {
                            VStack(alignment: .leading, spacing: 20) {
                                MicroDivider()
                                
                                Text("Extra Goals")
                                    .font(.title)
                            }
                        }
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                    }
                }
                .listStyle(.plain)
                .scrollIndicators(.hidden)
            }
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
        withAnimation {
            modelContext.insert(
                PlaceGoal(
                    name: name,
                    notes: notes,
                    image: imageData,
                    dueDate: dueDate
                )
            )
        }
    }
    
    private func updatePlace(_ place: PlaceGoal) {
        withAnimation {
            place.name = name
            place.notes = notes
            place.image = imageData
            place.dueDate = dueDate
        }
    }
    
    private func savePlace() {
        withAnimation {
            do {
                try modelContext.save()
                
                self.place = nil
                resetForm()
            } catch {
                print("Error saving PlaceGoal: \(error)")
            }
        }
    }
    
    private func deletePlace(set: IndexSet) {
        withAnimation {
            self.place = nil
            
            for offset in set {
                do {
                    modelContext.delete(sortedPlaces[offset])
                    try modelContext.save()
                } catch {
                    print("Error while deleting place: \(error)")
                }
            }
        }
    }
    
    private func resetForm() {
        withAnimation {
            self.name = ""
            self.notes = ""
            self.dueDate = Date()
            self.imageData = nil
        }
    }
}

//#Preview {
//    PlacesGoalsScreen { _ in }
//}
