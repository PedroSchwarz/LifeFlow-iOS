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
    
    @State private var milestone: FinancialGoal? = nil
    @State private var notes: String = ""
    @State private var income: Decimal = 0
    @State private var savings: Decimal = 0
    @State private var investments: Decimal = 0
    @State private var dueDate: Date = Date()
    
    private let currencies: [String] = [
        "AUD",
        "BRL",
        "EUR",
        "USD"
    ]
    
    var body: some View {
        ScrollViewReader { scroll in
            List {
                GoalSubtitle(title: "Track milestones for financial goals including income, investments, and savings.")
                
                ForEach(financial) { milestone in
                    HStack(alignment: .center, spacing: 20) {
                        GoalTimeline(centered: false, color: .financial)
                        FinancialItem(financial: milestone)
                    }
                    .swipeActions(edge: .leading) {
                        Button {
                            self.milestone = milestone
                            withAnimation {
                                scroll.scrollTo("bottom", anchor: .bottom)
                            }
                        } label: {
                            Image(systemName: "pencil")
                        }
                        .tint(.blue)
                    }
                }
                .onDelete { deletePath(set: $0) }
                .listRowSeparator(.hidden)
                
                HStack(alignment: .top, spacing: 20) {
                    GoalTimeline(centered: true, color: .financial)
                    
                    VStack(spacing: 20) {
                        VStack(alignment: .leading) {
                            Picker("Currency", selection: $currency) {
                                ForEach(currencies, id: \.self) {
                                    Text($0)
                                        .tag($0)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(.secondary)
                            .padding(.vertical, 8)
                            
                            HStack {
                                VStack(alignment: .leading) {
                                    Text("Income")
                                        .font(.title3)
                                    
                                    TextField("Income", value: $income, format: .currency(code: currency))
                                        .keyboardType(.decimalPad)
                                        .font(.title3)
                                        .foregroundStyle(.secondary)
                                        .focused($focused)
                                        .id(currency)
                                }
                                
                                Spacer()
                                
                                if self.milestone != nil {
                                    Button {
                                        self.milestone = nil
                                    } label: {
                                        Image(systemName: "trash")
                                    }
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
                            
                            DatePicker("Until Date", selection: $dueDate, displayedComponents: .date)
                            
                            Button {
                                if let milestone = self.milestone {
                                    updateMilestone(milestone)
                                } else {
                                    insertMilestone()
                                }
                                
                                saveMilestone()
                            } label: {
                                Image(systemName: "checkmark")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.glassProminent)
                            .tint(.green)
                            .disabled(income <= 0)
                        }
                    }
                    .listRowSeparator(.hidden)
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
        .onChange(of: milestone) { _, value in
            if let milestone = value {
                self.notes = milestone.notes
                self.income = milestone.income
                self.savings = milestone.savings
                self.investments = milestone.investments
                self.dueDate = milestone.dueDate
            } else {
                resetForm()
            }
        }
        .navigationTitle("Financial Milestones Goals Timeline")
    }
    
    private func insertMilestone() {
        modelContext.insert(
            FinancialGoal(
                notes: notes,
                income: income,
                savings: savings,
                investments: investments,
                dueDate: dueDate
            )
        )
    }
    
    private func updateMilestone(_ milestone: FinancialGoal) {
        milestone.notes = notes
        milestone.income = income
        milestone.savings = savings
        milestone.investments = investments
        milestone.dueDate = dueDate
    }
    
    private func saveMilestone() {
        do {
            try modelContext.save()
            
            self.milestone = nil
            resetForm()
        } catch {
            print("Error saving FinancialGoal: \(error)")
        }
    }
    
    private func deletePath(set: IndexSet) {
        for offset in set {
            do {
                modelContext.delete(financial[offset])
                try modelContext.save()
            } catch {
                print("Error while deleting milestone: \(error)")
            }
        }
    }
    
    private func resetForm() {
        self.notes = ""
        self.income = 0
        self.savings = 0
        self.investments = 0
        self.dueDate = Date()
    }
}

#Preview {
    FinancialGoalsScreen()
}
