//
//  FinancialGoalsScreen.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 06/01/26.
//

import SwiftUI
import SwiftData

struct FinancialGoalsScreen: View {
    @Environment(\.modelContext) private var modelContext
    
    @AppStorage("financialCurrency") private var currency: String = "USD"
    
    @FocusState private var focused: Bool
    
    @Query(sort: \FinancialGoal.dueDate, order: .forward) var financial: [FinancialGoal]
    
    @Bindable private var subscriptionService = SubscriptionsService.shared
    
    @State private var milestone: FinancialGoal? = nil
    @State private var saveFeedbackTrigger = 0
    @State private var notes: String = ""
    @State private var income: Decimal = 0
    @State private var incomeFrequency: IncomeFrequency = .monthly
    @State private var savings: Decimal = 0
    @State private var investments: Decimal = 0
    @State private var dueDate: Date = Date()
    
    private var sortedFinancial: [FinancialGoal] {
        if subscriptionService.isPremium { return financial }
        else { return Array(financial.prefix(3)) }
    }
    
    private var remainingGoals: [FinancialGoal] {
        Array(financial.dropFirst(3))
    }
    
    private var showLockedGoals: Bool {
        subscriptionService.isPremium == false && remainingGoals.isEmpty == false
    }
    
    private var hasReachedLimit: Bool {
        if milestone != nil { return false }
        if subscriptionService.isPremium { return false }
        else { return financial.count >= 3 }
    }
    
    let animation: Namespace.ID
    let onNavigate: (LifeGoal) -> Void
    
    /// Wide windows (iPad, iPhone Duo) show the goals as a grid of cards.
    @State private var isWide = false
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            Circle()
                .fill(.financial.opacity(0.3))
                .frame(width: 400, height: 400)
                .blur(radius: 50)
                .offset(x: -150, y: -150)
                .ignoresSafeArea(edges: [.top])
            
            ScrollViewReader { scroll in
                List {
                    GoalSubtitle(title: String(localized: ".financial.title", defaultValue: "Track milestones across income, investments, and savings."))
                    
                    MicroGoalPaywallLink(currentCount: sortedFinancial.count, goalName: String(localized: ".finances", defaultValue: "Financial"))
                    
                    if isWide {
                        MicroGoalTimelineGrid(items: sortedFinancial, color: .financial) { milestone in
                            FinancialItem(financial: milestone, isLocked: false)
                                .matchedTransitionSource(id: milestone.lifeGoal?.id ?? milestone.id, in: animation)
                        } actions: { milestone in
                            MicroGoalMenuActions(
                                lifeGoal: milestone.lifeGoal,
                                onOpenLifeGoal: onNavigate,
                                onEdit: {
                                    withAnimation {
                                        self.milestone = milestone
                                        scroll.scrollTo("bottom", anchor: .top)
                                    }
                                },
                                onDelete: {
                                    if let index = sortedFinancial.firstIndex(of: milestone) {
                                        deleteMilestone(set: IndexSet(integer: index))
                                    }
                                }
                            )
                        }
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                    } else {
                        ForEach(sortedFinancial) { milestone in
                            HStack(alignment: .center, spacing: 20) {
                                GoalTimeline(centered: false, color: .financial)
                                FinancialItem(financial: milestone, isLocked: false)
                                    .matchedTransitionSource(id: milestone.lifeGoal?.id ?? milestone.id, in: animation)
                            }
                            .swipeActions(edge: .leading) {
                                if let lifeGoal = milestone.lifeGoal {
                                    LifeGoalLinkButton {
                                        onNavigate(lifeGoal)
                                    }
                                }
                                
                                EditGoalButton {
                                    withAnimation {
                                        self.milestone = milestone
                                        scroll.scrollTo("bottom", anchor: .top)
                                    }
                                }
                            }
                        }
                        .onDelete { deleteMilestone(set: $0) }
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                    }
                    
                    if milestone != nil { MicroDivider() }
                    
                    HStack(alignment: .top, spacing: 20) {
                        GoalTimeline(centered: true, color: .financial)
                        
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                VStack(alignment: .leading, spacing: 16) {
                                    Text("Income")
                                        .font(.title3)

                                    TextField("Income", value: $income, format: .currency(code: currency))
                                        .keyboardType(.decimalPad)
                                        .font(.title3)
                                        .foregroundStyle(.secondary)
                                        .focused($focused)
                                        .id(currency)

                                    Picker("Frequency", selection: $incomeFrequency) {
                                        ForEach(IncomeFrequency.allCases, id: \.rawValue) {
                                            Text($0.label).tag($0)
                                        }
                                    }
                                    .pickerStyle(.segmented)
                                }

                                Spacer()

                                if self.milestone != nil {
                                    Button(String(localized: ".cancelEditing", defaultValue: "Cancel Editing"), systemImage: "trash") {
                                        withAnimation {
                                            self.milestone = nil
                                        }
                                    }
                                    .labelStyle(.iconOnly)
                                    .buttonStyle(.borderless)
                                    .tint(.red)
                                }
                            }
                            
                            Text("Savings")
                                .font(.title3)
                            
                            TextField("Savings", value: $savings, format: .currency(code: currency))
                                .keyboardType(.decimalPad)
                                .font(.title3)
                                .foregroundStyle(.secondary)
                                .focused($focused)
                                .id(currency)
                            
                            Text("Investments")
                                .font(.title3)
                            
                            TextField("Investments", value: $investments, format: .currency(code: currency))
                                .keyboardType(.decimalPad)
                                .font(.title3)
                                .foregroundStyle(.secondary)
                                .focused($focused)
                                .id(currency)
                            
                            TextField("Notes", text: $notes, axis: .vertical)
                                .textInputAutocapitalization(.sentences)
                                .lineLimit(1...5)
                                .font(.title3)
                                .foregroundStyle(.secondary)
                                .focused($focused)
                            
                            DatePicker("Target Date", selection: $dueDate, displayedComponents: .date)
                            
                            Button(action: submitMilestone) {
                                Label(String(localized: ".save", defaultValue: "Save"), systemImage: "checkmark")
                                    .labelStyle(.iconOnly)
                                    .frame(maxWidth: .infinity)
                            }
                            .sensoryFeedback(.impact(weight: .medium), trigger: saveFeedbackTrigger)
                            .buttonStyle(.glass)
                            .tint(.green)
                            .disabled(income <= 0)
                        }
                        .listRowSeparator(.hidden)
                    }
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .id("bottom")
                    .disabled(hasReachedLimit)
                    
                    if showLockedGoals {
                        Section {
                            LazyVGrid(columns: .init(repeating: .init(.flexible(), spacing: 16, alignment: .top), count: 2), spacing: 16) {
                                ForEach(remainingGoals) { milestone in
                                    FinancialItem(financial: milestone, isLocked: true)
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
            
            ToolbarItem {
                PrivacyButton()
            }
        }
        .onChange(of: milestone) { _, value in
            if let milestone = value {
                self.notes = milestone.notes
                self.income = milestone.income
                self.incomeFrequency = milestone.incomeFrequency
                self.savings = milestone.savings
                self.investments = milestone.investments
                self.dueDate = milestone.dueDate
            } else {
                resetForm()
            }
        }
        .onGeometryChange(for: Bool.self) { proxy in
            proxy.size.width >= 600
        } action: { isWide in
            self.isWide = isWide
        }
        .navigationTitle("Financial Milestones Goals Timeline")
    }
    
    private func submitMilestone() {
        saveFeedbackTrigger += 1
        
        if let milestone = self.milestone {
            updateMilestone(milestone)
        } else {
            insertMilestone()
        }

        saveMilestone()
    }
    
    private func insertMilestone() {
        withAnimation {
            modelContext.insert(
                FinancialGoal(
                    notes: notes,
                    income: income,
                    incomeFrequency: incomeFrequency,
                    savings: savings,
                    investments: investments,
                    dueDate: dueDate
                )
            )
        }
    }

    private func updateMilestone(_ milestone: FinancialGoal) {
        withAnimation {
            milestone.notes = notes
            milestone.income = income
            milestone.incomeFrequency = incomeFrequency
            milestone.savings = savings
            milestone.investments = investments
            milestone.dueDate = dueDate
        }
    }
    
    private func saveMilestone() {
        withAnimation {
            do {
                try modelContext.save()
                
                self.milestone = nil
                resetForm()
            } catch {
                print("Error saving FinancialGoal: \(error)")
            }
        }
    }
    
    private func deleteMilestone(set: IndexSet) {
        withAnimation {
            self.milestone = nil
            
            for offset in set {
                do {
                    modelContext.delete(sortedFinancial[offset])
                    try modelContext.save()
                } catch {
                    print("Error while deleting milestone: \(error)")
                }
            }
        }
    }
    
    private func resetForm() {
        withAnimation {
            self.notes = ""
            self.income = 0
            self.incomeFrequency = .monthly
            self.savings = 0
            self.investments = 0
            self.dueDate = Date()
        }
    }
}

//#Preview {
//    FinancialGoalsScreen { _ in }
//}
