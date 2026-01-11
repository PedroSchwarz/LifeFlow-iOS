//
//  PlaceGoal.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 05/01/26.
//

import Foundation
import SwiftData

@Model
final class PlaceGoal {
    @Attribute(.unique) var id: UUID = UUID()
    var name: String
    var notes: String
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
        image: Data? = nil,
        dueDate: Date
    ) {
        self.name = name
        self.notes = notes
        self.image = image
        self.dueDate = dueDate
        
        self.order = 1
        self.createdAt = .now
    }
}
