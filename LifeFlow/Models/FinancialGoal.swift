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
    var id: UUID = UUID()
    var notes: String = ""
    var income: Decimal = 0
    var savings: Decimal = 0
    var investments: Decimal = 0
    var dueDate: Date = Date()
    
    var lifeGoal: LifeGoal?
    var order: Int = 3
    var createdAt: Date = Date()
    
    var aiGenerated: Bool = false
    
    var isLinked: Bool {
        lifeGoal != nil
    }
    
    init(
        notes: String,
        income: Decimal,
        savings: Decimal,
        investments: Decimal,
        dueDate: Date,
        aiGenerated: Bool = false
    ) {
        self.id = UUID()
        self.notes = notes
        self.income = income
        self.savings = savings
        self.investments = investments
        self.dueDate = dueDate
        self.order = 3
        self.createdAt = .now
        self.aiGenerated = aiGenerated
    }
}
