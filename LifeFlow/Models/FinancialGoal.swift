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
    var incomeFrequency: IncomeFrequency = IncomeFrequency.monthly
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

    var annualizedIncome: Decimal {
        switch incomeFrequency {
        case .monthly: return income * 12
        case .annual: return income
        }
    }

    init(
        notes: String,
        income: Decimal,
        incomeFrequency: IncomeFrequency = .monthly,
        savings: Decimal,
        investments: Decimal,
        dueDate: Date,
        aiGenerated: Bool = false
    ) {
        self.id = UUID()
        self.notes = notes
        self.income = income
        self.incomeFrequency = incomeFrequency
        self.savings = savings
        self.investments = investments
        self.dueDate = dueDate
        self.order = 3
        self.createdAt = .now
        self.aiGenerated = aiGenerated
    }
}

enum IncomeFrequency: String, CaseIterable, Codable {
    case monthly
    case annual

    var label: String {
        switch self {
        case .monthly: return String(localized: ".monthly", defaultValue: "Monthly")
        case .annual: return String(localized: ".annual", defaultValue: "Annual")
        }
    }

    var suffix: String {
        switch self {
        case .monthly: return String(localized: ".perMonth", defaultValue: "/mo")
        case .annual: return String(localized: ".perYear", defaultValue: "/yr")
        }
    }

    var unitWord: String {
        switch self {
        case .monthly: return "month"
        case .annual: return "year"
        }
    }
}
