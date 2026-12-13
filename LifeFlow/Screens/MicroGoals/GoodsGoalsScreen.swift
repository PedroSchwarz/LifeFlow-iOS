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
    
    @Bindable private var subscriptionService = SubscriptionsService.shared
    
    @State private var good: GoodGoal? = nil
    @State private var saveFeedbackTrigger = 0
    @State private var name: String = ""
    @State private var notes: String = ""
    @State private var price: Decimal = 0
    @State private var dueDate: Date = Date()
    @State private var imageData: Data? = nil
    
    private var sortedGoods: [GoodGoal] {
        if subscriptionService.isPremium { return goods }
        else { return Array(goods.prefix(3)) }
    }
    
    private var hasReachedLimit: Bool {
        if good != nil { return false }
        if subscriptionService.isPremium { return false }
        else { return goods.count >= 3 }
    }
    
    let onNavigate: (LifeGoal) -> Void
    
    /// Wide windows (iPad, iPhone Duo) show the goals as a grid of cards.
    @State private var isWide = false
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            Circle()
                .fill(.goods.opacity(0.3))
                .frame(width: 400, height: 400)
                .blur(radius: 50)
                .offset(x: -150, y: -150)
                .ignoresSafeArea(edges: [.top])
            
            ScrollViewReader { scroll in
                List {
                    GoalSubtitle(title: String(localized: ".goods.title", defaultValue: "Keep track of the assets you plan to own."))
                    
                    MicroGoalPaywallLink(currentCount: sortedGoods.count, goalName: String(localized: ".goods", defaultValue: "Goods"))
                    
                    if isWide {
                        MicroGoalTimelineGrid(items: sortedGoods, color: .goods) { good in
                            GoodItem(good: good, collapsed: false)
                        } actions: { good in
                            MicroGoalMenuActions(
                                lifeGoal: good.lifeGoal,
                                onOpenLifeGoal: onNavigate,
                                onEdit: {
                                    withAnimation {
                                        self.good = good
                                        scroll.scrollTo("bottom", anchor: .top)
                                    }
                                },
                                onDelete: {
                                    if let index = sortedGoods.firstIndex(of: good) {
                                        deleteGood(set: IndexSet(integer: index))
                                    }
                                }
                            )
                        }
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                    } else {
                        ForEach(sortedGoods) { good in
                            HStack(alignment: .center, spacing: 20) {
                                GoalTimeline(centered: false, color: .goods)
                                GoodItem(good: good, collapsed: false)
                            }
                            .swipeActions(edge: .leading) {
                                if let lifeGoal = good.lifeGoal {
                                    LifeGoalLinkButton {
                                        onNavigate(lifeGoal)
                                    }
                                }
                                
                                EditGoalButton {
                                    withAnimation {
                                        self.good = good
                                        scroll.scrollTo("bottom", anchor: .top)
                                    }
                                }
                            }
                        }
                        .onDelete { deleteGood(set: $0) }
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                    }
                    
                    if good != nil {
                        MicroDivider()
                    }
                    
                    HStack(alignment: .top, spacing: 20) {
                        GoalTimeline(centered: true, color: .goods)
                        
                        VStack(spacing: 16) {
                            HStack {
                                TextField("Name", text: $name)
                                    .textInputAutocapitalization(.words)
                                    .font(.title2)
                                    .focused($focused)
                                
                                Spacer()
                                
                                if self.good != nil {
                                    Button(String(localized: ".cancelEditing", defaultValue: "Cancel Editing"), systemImage: "trash") {
                                        withAnimation {
                                            self.good = nil
                                        }
                                    }
                                    .labelStyle(.iconOnly)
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
                            
                            GoalImagePreview(data: imageData, maxHeight: .infinity)
                            
                            GoalImagePicker(data: imageData) { image in
                                self.imageData = image
                            }
                            
                            DatePicker("Target Date", selection: $dueDate, displayedComponents: .date)
                            
                            Button(action: submitGood) {
                                Label(String(localized: ".save", defaultValue: "Save"), systemImage: "checkmark")
                                    .labelStyle(.iconOnly)
                                    .frame(maxWidth: .infinity)
                            }
                            .sensoryFeedback(.impact(weight: .medium), trigger: saveFeedbackTrigger)
                            .buttonStyle(.glass)
                            .tint(.green)
                            .disabled(name.isEmpty)
                        }
                    }
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .id("bottom")
                    .disabled(hasReachedLimit)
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
        .onGeometryChange(for: Bool.self) { proxy in
            proxy.size.width >= 600
        } action: { isWide in
            self.isWide = isWide
        }
        .navigationTitle("Goods Goals Timeline")
    }
    
    private func submitGood() {
        saveFeedbackTrigger += 1
        
        if let good = self.good {
            updateGood(good)
        } else {
            insertGood()
        }
        saveGood()
    }
    
    private func insertGood() {
        withAnimation {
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
    }
    
    private func updateGood(_ good: GoodGoal) {
        withAnimation {
            good.name = name
            good.notes = notes
            good.price = price
            good.image = imageData
            good.dueDate = dueDate
        }
    }
    
    private func saveGood() {
        withAnimation {
            do {
                try modelContext.save()
                
                self.good = nil
                resetForm()
            } catch {
                print("Error saving GoodGoal: \(error)")
            }
        }
    }
    
    private func deleteGood(set: IndexSet) {
        withAnimation {
            self.good = nil
            
            for offset in set {
                do {
                    modelContext.delete(sortedGoods[offset])
                    try modelContext.save()
                } catch {
                    print("Error while deleting good: \(error)")
                }
            }
        }
    }
    
    private func resetForm() {
        withAnimation {
            self.name = ""
            self.notes = ""
            self.price = 0
            self.dueDate = Date()
            self.imageData = nil
        }
    }
}

#Preview {
    GoodsGoalsScreen { _ in }
}
