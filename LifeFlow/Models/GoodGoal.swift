//
//  GoodGoal.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 05/01/26.
//

import Foundation
import SwiftData

@Model
final class GoodGoal {
    var id: UUID = UUID()
    var name: String = ""
    var notes: String = ""
    var price: Decimal = 0
    @Attribute(.externalStorage) var image: Data?
    var dueDate: Date = Date()
    
    var lifeGoal: LifeGoal?
    var order: Int = 4
    var createdAt: Date = Date()
    
    var aiGenerated: Bool = false
    
    var isLinked: Bool {
        lifeGoal != nil
    }
    
    init(
        name: String,
        notes: String,
        price: Decimal,
        image: Data? = nil,
        dueDate: Date,
        aiGenerated: Bool = false
    ) {
        self.id = UUID()
        self.name = name
        self.notes = notes
        self.price = price
        self.image = image
        self.dueDate = dueDate
        self.order = 4
        self.createdAt = .now
        self.aiGenerated = aiGenerated
    }
}
