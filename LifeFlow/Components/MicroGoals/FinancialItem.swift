//
//  FinancialItem.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 06/01/26.
//

import SwiftUI

struct FinancialItem: View {
    let financial: FinancialGoal
    let isLocked: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if isLocked == false {
                MicroGoalItemHeader(
                    dueDate: financial.dueDate,
                    isLinked: financial.isLinked,
                    aiGenerated: financial.aiGenerated
                )
            }
            
            if isLocked == false {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    CurrencyText(amount: financial.income, font: .largeTitle)
                    Text(financial.incomeFrequency.suffix)
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }
            } else {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    CurrencyText(amount: financial.income, font: .title3)
                    Text(financial.incomeFrequency.suffix)
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Spacer(minLength: 16)
                }
            }
           
            if isLocked == false {
                HStack {
                    VStack(alignment: .leading) {
                        Text("Savings")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                        
                        
                        CurrencyText(amount: financial.savings, font: .title3)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing) {
                        Text("Investments")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                        
                        CurrencyText(amount: financial.investments, font: .title3)
                    }
                }
            } else {
                VStack {
                    VStack(alignment: .leading) {
                        Text("Savings")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                        
                        
                        CurrencyText(amount: financial.savings, font: .headline)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .leading) {
                        Text("Investments")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                        
                        CurrencyText(amount: financial.investments, font: .headline)
                    }
                }
            }
            
            if isLocked == false, financial.notes.isEmpty == false {
                Text(financial.notes)
                    .foregroundStyle(.secondary)
            }
        }
        .disabled(isLocked)
        .opacity(isLocked ? 0.5 : 1)
        .if(isLocked) {
            $0.overlay(alignment: .topTrailing, content: {
                Image(systemName: "lock")
                    .foregroundStyle(.goods)
                    .accessibilityLabel(String(localized: ".locked", defaultValue: "Locked"))
            })
        }
        .accessibilityElement(children: .combine)
    }
}
