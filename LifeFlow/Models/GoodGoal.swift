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
    @Attribute(.unique)  var id: UUID = UUID()
    var name: String
    var notes: String
    var price: Decimal
    @Attribute(.externalStorage) var image: Data?
    var dueDate: Date
    
    var lifeGoal: LifeGoal?
    var order: Int
    var createdAt: Date
    
    var isLinked: Bool {
        lifeGoal != nil
    }
    
    init(
        name: String,
        notes: String,
        price: Decimal,
        image: Data? = nil,
        dueDate: Date
    ) {
        self.name = name
        self.notes = notes
        self.price = price
        self.image = image
        
        self.dueDate = dueDate
        self.order = 4
        self.createdAt = .now
    }
}
