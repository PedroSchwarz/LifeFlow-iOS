//
//  Item.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 05/01/26.
//

import Foundation
import SwiftData

@Model
final class CareerGoal {
    @Attribute(.unique)  var id: UUID = UUID()
    var title: String
    var notes: String
    var companyName: String
    var companySize: CompanySize
    var dueDate: Date
    
    var lifeGoal: LifeGoal?
    var order: Int
    var createdAt: Date
    
    var isLinked: Bool {
        lifeGoal != nil
    }
    
    init(
        title: String,
        notes: String,
        companyName: String,
        companySize: CompanySize,
        dueDate: Date
    ) {
        self.title = title
        self.notes = notes
        self.companyName = companyName
        self.companySize = companySize
        self.dueDate = dueDate
        
        self.order = 2
        self.createdAt = .now
    }
}

enum CompanySize: String, CaseIterable, Codable {
    case startup
    case small
    case medium
    case large
    
    var value: String {
        switch (self) {
        case .large: return String(localized: ".companySizeLarge", defaultValue: "Large")
        case .medium: return String(localized: ".companySizeMedium", defaultValue: "Medium")
        case .small: return String(localized: ".companySizeSmall", defaultValue: "Small")
        case .startup: return String(localized: ".companySizeStartup", defaultValue: "Startup")
        }
    }
}
