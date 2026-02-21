//
//  GeneratedSuggestion.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 15/02/26.
//

import Foundation
import FoundationModels

@Generable
struct GeneratedSuggestion: Codable, Identifiable {
    @Guide(description: "Name or Title of the goal. It must be concise and not too long. Don't put companies names here. Don't put money amounts here.")
    let name: String
    @Guide(description: "Notes that describe more details about the goal. If the Name or Title is too long, put the rest of the information here.")
    let notes: String
    @Guide(description: "Name of the company to work for mentioned by the user. Only for Career goals. Optional")
    let companyName: String?
    @Guide(description: "Income amount mentioned by the user. Anytime users mention something related to income. Only for Financial goals. Consider USD as the default global currency. Optional")
    let income: Decimal?
    @Guide(description: "Investments amount mentioned by the user. Anytime users mention something related to investments. Only for Financial goals. Consider USD as the default global currency. Optional")
    let investments: Decimal?
    @Guide(description: "Savings amount mentioned by the user. Anytime users mention something related to savings. Only for Financial goals. Consider USD as the default global currency. Optional")
    let savings: Decimal?
    @Guide(description: "Price of the asset mentioned by the user. Anytime users mention something related to the price of items. Only for Goods goals. Consider USD as the default global currency. Optional")
    let price: Decimal?
    @Guide(description: "Expected outcome that would be expected for a specific skill/hobby. Only for Skills goals. Optional")
    let expectedOutcome: String?
    @Guide(description: "The suggested target date for the goal to be achieved.")
    let date: String
    @Guide(description: "The category of the goal based on what it is for")
    let type: SuggestionCategory
    
    var id: String = UUID().uuidString
    
    var formattedDate: Date {
        let formatter = ISO8601DateFormatter()
        return formatter.date(from: date) ?? .now
    }
}

@Generable
enum SuggestionCategory: String, CaseIterable, Codable {
    case place
    case career
    case financial
    case goods
    case skils
}

extension GeneratedSuggestion {
    static let placeExample: Self = .init(
        name: "Asia",
        notes: "Visit countries like Japan, Singapore, and Malaysia",
        companyName: nil,
        income: nil,
        investments: nil,
        savings: nil,
        price: nil,
        expectedOutcome: nil,
        date: "mock date, use target date",
        type: .place
    )
    
    static let careerExample: Self = .init(
        name: "Mid-Senior Developer",
        notes: "Find a job in Europe as developer with React, Swift",
        companyName: nil,
        income: nil,
        investments: nil,
        savings: nil,
        price: nil,
        expectedOutcome: nil,
        date: "mock date, use target date",
        type: .career
    )
    
    static let careerExample2: Self = .init(
        name: "Senior Developer",
        notes: "Work at Apple with Swift.",
        companyName: "Apple",
        income: nil,
        investments: nil,
        savings: nil,
        price: nil,
        expectedOutcome: nil,
        date: "mock date, use target date",
        type: .career
    )
    
    static let financialExample: Self = .init(
        name: "Asia Trip",
        notes: "Mid-Senior Developer Job Income in Asia",
        companyName: nil,
        income: 10000,
        investments: nil,
        savings: 20000,
        price: nil,
        expectedOutcome: nil,
        date: "mock date, use target date",
        type: .financial
    )
    
    static let goodsExample: [Self] = [
        .init(
            name: "Apartment",
            notes: "Unit in Berlin",
            companyName: nil,
            income: nil,
            investments: nil,
            savings: nil,
            price: 200000,
            expectedOutcome: nil,
            date: "mock date, use target date",
            type: .goods
        ),
        .init(
            name: "Car",
            notes: "Toyota",
            companyName: nil,
            income: nil,
            investments: nil,
            savings: nil,
            price: 10000,
            expectedOutcome: nil,
            date: "mock date, use target date",
            type: .goods
        )
    ]
    
    static let skillsExample: [Self] = [
        .init(
            name: "Learn French",
            notes: "Learn to speak French for a year",
            companyName: nil,
            income: nil,
            investments: nil,
            savings: nil,
            price: nil,
            expectedOutcome: "Be able to maintain a conversation",
            date: "mock date, use target date",
            type: .skils
        ),
        .init(
            name: "Gym",
            notes: "Join a gym",
            companyName: nil,
            income: nil,
            investments: nil,
            savings: nil,
            price: nil,
            expectedOutcome: "Lose a few pounds (25lbs)",
            date: "mock date, use target date",
            type: .skils
        )
    ]
}
