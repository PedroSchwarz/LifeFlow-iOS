//
//  SkillGoal.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 05/01/26.
//

import Foundation
import SwiftData

@Model
final class SkillGoal {
    var id: UUID = UUID()
    var name: String = ""
    var notes: String = ""
    var expectedOutcome: String = ""
    @Attribute(.externalStorage) var image: Data?
    var dueDate: Date = Date()
    
    var lifeGoal: LifeGoal?
    var order: Int = 5
    var createdAt: Date = Date()
    
    var aiGenerated: Bool = false
    
    var isLinked: Bool {
        lifeGoal != nil
    }
    
    init(
        name: String,
        notes: String,
        expectedOutcome: String,
        image: Data? = nil,
        dueDate: Date,
        aiGenerated: Bool = false
    ) {
        self.id = UUID()
        self.name = name
        self.notes = notes
        self.expectedOutcome = expectedOutcome
        self.image = image
        self.dueDate = dueDate
        self.order = 5
        self.createdAt = .now
        self.aiGenerated = aiGenerated
    }
}
