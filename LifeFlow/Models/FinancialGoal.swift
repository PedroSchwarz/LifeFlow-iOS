//
//  FinancialGoal.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 05/01/26.
//

import Foundation
import SwiftData

@Model
final class FinancialGoal {
    @Attribute(.unique)  var id: UUID = UUID()
    var notes: String
    var income: Decimal
    var savings: Decimal
    var investments: Decimal
    var dueDate: Date
    
    var lifeGoal: LifeGoal?
    var order: Int
    var createdAt: Date
    
    var isLinked: Bool {
        lifeGoal != nil
    }
    
    init(
        notes: String,
        income: Decimal,
        savings: Decimal,
        investments: Decimal,
        dueDate: Date
    ) {
        self.notes = notes
        self.income = income
        self.savings = savings
        self.investments = investments
        
        self.dueDate = dueDate
        self.order = 3
        self.createdAt = .now
    }
}
