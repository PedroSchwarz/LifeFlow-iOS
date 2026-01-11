//
//  GoodsGoalsScreen.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 06/01/26.
//

import SwiftUI
import SwiftData

struct GoodsGoalsScreen: View {
    @Environment(\.modelContext) private var modelContext
    
    @AppStorage("financialCurrency") private var currency: String = "USD"
    
    @FocusState private var focused: Bool
    
    @Query(sort: \GoodGoal.dueDate, order: .forward) var goods: [GoodGoal]
    
    @State private var good: GoodGoal? = nil
    @State private var name: String = ""
    @State private var notes: String = ""
    @State private var price: Decimal = 0
    @State private var dueDate: Date = Date()
    @State private var imageData: Data? = nil
    
    let onNavigate: (LifeGoal) -> Void
    
    var body: some View {
        ScrollViewReader { scroll in
            List {
                GoalSubtitle(title: "Track any goods you want to acquire.")
                
                ForEach(goods) { good in
                    HStack(alignment: .center, spacing: 20) {
                        GoalTimeline(centered: false, color: .goods)
                        GoodItem(good: good, collapsed: false)
                    }
                    .swipeActions(edge: .leading) {
                        EditGoalButton {
                            withAnimation {
                                self.good = good
                                scroll.scrollTo("bottom", anchor: .bottom)
                            }
                        }
                        
                        if let lifeGoal = good.lifeGoal {
                            LifeGoalLinkButton {
                                onNavigate(lifeGoal)
                            }
                        }
                    }
                }
                .onDelete { deleteGood(set: $0) }
                .listRowSeparator(.hidden)
                
                HStack(alignment: .top, spacing: 20) {
                    GoalTimeline(centered: true, color: .goods)
                    
                    VStack(spacing: 20) {
                        VStack {
                            HStack {
                                TextField("Good's Name", text: $name)
                                    .textInputAutocapitalization(.words)
                                    .font(.title2)
                                    .focused($focused)
                                
                                Spacer()
                                
                                if self.good != nil {
                                    Button {
                                        self.good = nil
                                    } label: {
                                        Image(systemName: "trash")
                                    }
                                    .buttonStyle(.borderless)
                                    .tint(.red)
                                }
                            }
                            
                            TextField("Price", value: $price, format: .currency(code: currency))
                                .keyboardType(.decimalPad)
                                .font(.title3)
                                .foregroundStyle(.secondary)
                                .focused($focused)
                            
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
                            if let good = self.good {
                                updateGood(good)
                            } else {
                                insertGood()
                            }
                            saveGood()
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
            
            ToolbarItem {
                PrivacyButton()
            }
        }
        .onChange(of: good) { _, value in
            if let good = value {
                self.name = good.name
                self.notes = good.notes
                self.price = good.price
                self.imageData = good.image
                self.dueDate = good.dueDate
            } else {
                resetForm()
            }
        }
        .navigationTitle("Goods Goals Timeline")
    }
    
    private func insertGood() {
        modelContext.insert(
            GoodGoal(
                name: name,
                notes: notes,
                price: price,
                image: imageData,
                dueDate: dueDate
            )
        )
    }
    
    private func updateGood(_ good: GoodGoal) {
        good.name = name
        good.notes = notes
        good.price = price
        good.image = imageData
        good.dueDate = dueDate
    }
    
    private func saveGood() {
        do {
            try modelContext.save()
            
            self.good = nil
            resetForm()
        } catch {
            print("Error saving GoodGoal: \(error)")
        }
    }
    
    private func deleteGood(set: IndexSet) {
        for offset in set {
            do {
                modelContext.delete(goods[offset])
                try modelContext.save()
            } catch {
                print("Error while deleting good: \(error)")
            }
        }
    }
    
    private func resetForm() {
        self.name = ""
        self.notes = ""
        self.price = 0
        self.dueDate = Date()
        self.imageData = nil
    }
}

#Preview {
    GoodsGoalsScreen { _ in }
}
