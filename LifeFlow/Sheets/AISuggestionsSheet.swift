//
//  AISuggestionsSheet.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 15/02/26.
//

import SwiftUI

struct AISuggestionsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    @AppStorage("financialCurrency") private var currency: String = "USD"
    
    @State private var suggestions: [GeneratedSuggestion]
    
    init(suggestions: [GeneratedSuggestion]) {
        self._suggestions = State(initialValue: suggestions)
    }
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(suggestions, id: \.id) { suggestion in
                    Section {
                        VStack(alignment: .leading, spacing: 16) {
                            Text(suggestion.formattedDate, format: .dateTime.day().month(.abbreviated).year())
                                .font(.headline)
                                .foregroundStyle(.secondary)
                            
                            Text(suggestion.name)
                                .font(.title2).bold()
                            
                            Text(suggestion.notes)
                                .font(.title3)
                            
                            switch suggestion.type {
                            case .place: EmptyView()
                            case .career: if let companyName = suggestion.companyName {
                                Text(companyName)
                            }
                            case .financial: if let income = suggestion.income {
                                Text(income, format: .currency(code: currency))
                            } else if let investments = suggestion.investments {
                                Text(investments, format: .currency(code: currency))
                            } else if let savings = suggestion.savings {
                                Text(savings, format: .currency(code: currency))
                            }
                            case .goods: if let price = suggestion.price {
                                Text(price, format: .currency(code: currency))
                            }
                            case .skils: if let expectedOutcome = suggestion.expectedOutcome {
                                Text(expectedOutcome)
                            }
                            }
                        }
                    } header: {
                        let color = switch suggestion.type {
                        case .place: Color.places
                        case .career: Color.career
                        case .financial: Color.financial
                        case .goods: Color.goods
                        case .skils: Color.skills
                        }
                        
                        HStack {
                            Circle()
                                .fill(color)
                                .frame(width: 16, height: 16)
                            
                            switch suggestion.type {
                            case .place: Text("Place")
                            case .career: Text("Career")
                            case .financial: Text("Financial")
                            case .goods: Text("Goods")
                            case .skils: Text("Skills")
                            }
                        }
                        .font(.title)
                    }
                    .swipeActions(edge: .leading) {
                        Button {
                            
                        } label: {
                            Image(systemName: "plus")
                        }
                        .tint(.green)
                    }
                }
                .onDelete { dismissSuggestion(set: $0) }
                .listRowSeparator(.hidden)
            }
            .listStyle(.plain)
            .scrollIndicators(.hidden)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(role: .close) { dismiss() }
                }
            }
            .navigationTitle("AI Goal Suggestions")
        }
    }
    
    private func dismissSuggestion(set: IndexSet) {
        withAnimation {
            for index in set {
                self.suggestions.remove(at: index)
            }
        }
    }
}

#Preview {
    AISuggestionsSheet(suggestions: [])
}
