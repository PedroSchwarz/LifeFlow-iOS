//
//  AISuggestionsSheet.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 15/02/26.
//

import SwiftUI
import SwiftData

struct AISuggestionsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    @AppStorage("financialCurrency") private var currency: String = "USD"
    
    @State private var suggestions: [GeneratedSuggestion] = []
    @State private var insertedCount = 0
    
    init(suggestions: [GeneratedSuggestion]) {
        self._suggestions = State(initialValue: suggestions)
    }
    
    // MARK: - Grouped Data
    
    private var groupedSuggestions: [SuggestionCategory: [GeneratedSuggestion]] {
        Dictionary(grouping: suggestions, by: { $0.type })
    }
    
    private let sortedTypes: [SuggestionCategory] = [.place, .career, .financial, .goods, .skils]
    
    private var isSuggestionsEmpty: Bool {
        suggestions.isEmpty
    }
    
    // MARK: - Body
    
    var body: some View {
        // Group once per body evaluation rather than once per section.
        let grouped = groupedSuggestions
        
        NavigationStack {
            List {
                ForEach(sortedTypes, id: \.self) { type in
                    if let items = grouped[type], !items.isEmpty {
                        
                        Section {
                            ForEach(items, id: \.id) { suggestion in
                                suggestionRow(suggestion)
                                    .listRowSeparator(.hidden)
                            }
                            .onDelete { indexSet in
                                delete(from: items, indexSet: indexSet)
                            }
                        } header: {
                            Text(title(for: type))
                                .font(.title)
                        }
                    }
                }
            }
            .listStyle(.plain)
            .scrollIndicators(.hidden)
            .sensoryFeedback(.impact(weight: .medium), trigger: insertedCount)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(role: .close) { dismiss() }
                }
            }
            .onChange(of: isSuggestionsEmpty) { _, newValue in
                if newValue { dismiss() }
            }
            .navigationTitle("Suggestions")
        }
    }
    
    private func title(for type: SuggestionCategory) -> String {
        switch type {
        case .place: return String(localized: ".places", defaultValue: "Places")
        case .career: return String(localized: ".career", defaultValue: "Career")
        case .financial: return String(localized: ".finances", defaultValue: "Finances")
        case .goods: return String(localized: ".goods", defaultValue: "Goods")
        case .skils: return String(localized: "Skills", defaultValue: "Skills")
        }
    }
    
    // MARK: - Row
    
    @ViewBuilder
    private func suggestionRow(_ suggestion: GeneratedSuggestion) -> some View {
        let color = switch suggestion.type {
        case .place: Color.places
        case .career: Color.career
        case .financial: Color.financial
        case .goods: Color.goods
        case .skils: Color.skills
        }
        
        ZStack(alignment: .bottomTrailing) {
            Circle()
                .fill(color.opacity(1))
                .frame(width: 120, height: 120)
                .blur(radius: 10)
                .phaseAnimator(reduceMotion ? [false] : [false, true]) { content, phase in
                    if reduceMotion {
                        // A fixed spot: random values would make the blob jump on every update.
                        content
                            .offset(x: -60, y: -30)
                    } else {
                        content
                            .scaleEffect(phase ? Double.random(in: 1.05...1.5) : Double.random(in: 0.95...0.98))
                            .offset(
                                x: phase ? Double.random(in: -120...5) + Double.random(in: 2...5) : Double.random(in: -120...5) - Double.random(in: 2...5),
                                y: phase ? Double.random(in: -70...5) + Double.random(in: 3...6) : Double.random(in: -70...5) - Double.random(in: 3...6)
                            )
                    }
                } animation: { _ in
                        .easeInOut(duration: Double.random(in: 3.0...4.5))
                        .delay(Double.random(in: 0.2...0.8))
                }
                .ignoresSafeArea(edges: [.top])
            
            VStack(alignment: .leading, spacing: 16) {
                Text(suggestion.formattedDate, format: .dateTime.day().month(.abbreviated).year())
                    .font(.headline)
                    .foregroundStyle(.secondary)
                
                Text(suggestion.name)
                    .font(.title3)
                    .bold()
                
                Text(suggestion.notes)
                    .font(.headline)
                    .foregroundStyle(.secondary)
                
                switch suggestion.type {
                    
                case .place:
                    EmptyView()
                    
                case .career:
                    if let companyName = suggestion.companyName {
                        Text(companyName)
                    }
                    
                case .financial:
                    if let income = suggestion.income {
                        Text("Income")
                            .bold()
                        Text(income, format: .currency(code: currency))
                    } else if let savings = suggestion.savings {
                        Text("Savings")
                            .bold()
                        Text(savings, format: .currency(code: currency))
                    } else if let investments = suggestion.investments {
                        Text("Investments")
                            .bold()
                        Text(investments, format: .currency(code: currency))
                    }
                    
                case .goods:
                    if let price = suggestion.price {
                        Text(price, format: .currency(code: currency))
                    }
                    
                case .skils:
                    if let expectedOutcome = suggestion.expectedOutcome {
                        Text(expectedOutcome)
                    }
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassEffect(in: .rect(cornerRadius: 8))
        }
        .clipShape(.rect(cornerRadius: 8))
        .accessibilityElement(children: .combine)
        .swipeActions(edge: .leading) {
            Button(String(localized: ".add", defaultValue: "Add"), systemImage: "plus") {
                insert(from: suggestion)
            }
            .labelStyle(.iconOnly)
            .tint(.green)
        }
    }
    
    // MARK: - Insert
    
    private func insert(from suggestion: GeneratedSuggestion) {
        insertedCount += 1
        
        do {
            let item = try makePersistentModel(from: suggestion)
            
            modelContext.insert(item)
            try modelContext.save()
            
            withAnimation {
                suggestions.removeAll { $0.id == suggestion.id }
            }
            
        } catch {
            print("Failed to save suggestion (\(suggestion.type)): \(error.localizedDescription)")
        }
    }
    
    private func makePersistentModel(from suggestion: GeneratedSuggestion) throws -> any PersistentModel {
        switch suggestion.type {
        case .place:
            return PlaceGoal(
                name: suggestion.name,
                notes: suggestion.notes,
                dueDate: suggestion.formattedDate,
                aiGenerated: true
            )
            
        case .career:
            return CareerGoal(
                title: suggestion.name,
                notes: suggestion.notes,
                companyName: suggestion.companyName ?? "",
                companySize: .small,
                dueDate: suggestion.formattedDate,
                aiGenerated: true
            )
            
        case .financial:
            return FinancialGoal(
                notes: suggestion.notes,
                income: suggestion.income ?? 0,
                savings: suggestion.savings ?? 0,
                investments: suggestion.investments ?? 0,
                dueDate: suggestion.formattedDate,
                aiGenerated: true
            )
            
        case .goods:
            return GoodGoal(
                name: suggestion.name,
                notes: suggestion.notes,
                price: suggestion.price ?? 0,
                dueDate: suggestion.formattedDate,
                aiGenerated: true
            )
            
        case .skils:
            return SkillGoal(
                name: suggestion.name,
                notes: suggestion.notes,
                expectedOutcome: suggestion.expectedOutcome ?? "",
                dueDate: suggestion.formattedDate,
                aiGenerated: true
            )
        }
    }

    
    // MARK: - Delete
    
    private func delete(from items: [GeneratedSuggestion], indexSet: IndexSet) {
        withAnimation {
            let idsToDelete = indexSet.map { items[$0].id }
            suggestions.removeAll { idsToDelete.contains($0.id) }
        }
    }
}

#Preview {
    AISuggestionsSheet(suggestions: [])
}
