//
//  FinancialItem.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 06/01/26.
//

import SwiftUI

struct FinancialItem: View {
    let financial: FinancialGoal
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            MicroGoalItemHeader(
                dueDate: financial.dueDate,
                isLinked: financial.isLinked,
                aiGenerated: financial.aiGenerated
            )
            
            CurrencyText(amount: financial.income, font: .largeTitle)
            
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
            
            if financial.notes.isEmpty == false {
                Text(financial.notes)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
