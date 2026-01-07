//
//  FinancialItem.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 06/01/26.
//

import SwiftUI

struct FinancialItem: View {
    @AppStorage("financialCurrency") private var currency: String = "USD"
    
    let financial: FinancialGoal
    
    var body: some View {
        VStack(alignment: .leading) {
            Text(financial.dueDate, format: .dateTime.month().year())
                .font(.headline)
                .foregroundStyle(.secondary)
            
            Text(financial.income, format: .currency(code: currency))
                .font(.largeTitle)
            
            HStack {
                VStack(alignment: .leading) {
                    Text("Savings")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                    
                    Text(financial.savings, format: .currency(code: currency))
                        .font(.title3)
                }
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text("Investments")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                    
                    Text(financial.investments, format: .currency(code: currency))
                        .font(.title3)
                }
            }
            .padding(.vertical, 4)
            
            if financial.notes.isEmpty == false {
                Text(financial.notes)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
